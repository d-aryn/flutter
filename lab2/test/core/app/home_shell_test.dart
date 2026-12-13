import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:reading_tracker/core/app/home_shell.dart';
import 'package:reading_tracker/features/account/profile_model.dart';
import 'package:reading_tracker/features/account/settings_model.dart';
import 'package:reading_tracker/features/catalogue/book_subject.dart';
import 'package:reading_tracker/features/catalogue/catalogue_model.dart';
import 'package:reading_tracker/features/catalogue/fake_book_repository.dart';
import 'package:reading_tracker/features/shelf/fake_shelf_repository.dart';
import 'package:reading_tracker/features/shelf/shelf_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  testWidgets('the shell loads both lists on start without build errors', (
    tester,
  ) async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    final prefs = SharedPreferencesAsync();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) =>
                SettingsModel(prefs, dark: false, subject: BookSubject.fantasy),
          ),
          ChangeNotifierProvider(
            create: (_) => ProfileModel(prefs, Directory.systemTemp),
          ),
          ChangeNotifierProvider(
            create: (_) => CatalogueModel(
              FakeBookRepository(delay: Duration.zero),
              subject: BookSubject.fantasy,
            ),
          ),
          ChangeNotifierProvider(
            create: (_) =>
                ShelfModel(FakeShelfRepository(delay: Duration.zero)),
          ),
        ],
        child: const MaterialApp(home: HomeShell()),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('The Lord of the Rings'), findsOneWidget);
    // the badge: two entries on the fake shelf
    expect(find.text('2'), findsWidgets);
  });
}
