import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:reading_tracker/core/app/app.dart';
import 'package:reading_tracker/core/storage/secure_store.dart';
import 'package:reading_tracker/features/account/auth_model.dart';
import 'package:reading_tracker/features/account/fake_auth_repository.dart';
import 'package:reading_tracker/features/account/profile_model.dart';
import 'package:reading_tracker/features/account/settings_model.dart';
import 'package:reading_tracker/features/catalogue/book_repository.dart';
import 'package:reading_tracker/features/catalogue/book_subject.dart';
import 'package:reading_tracker/features/catalogue/catalogue_model.dart';
import 'package:reading_tracker/features/catalogue/fake_book_repository.dart';
import 'package:reading_tracker/features/shelf/fake_shelf_repository.dart';
import 'package:reading_tracker/features/shelf/shelf_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

class _MemoryStore implements SecureStore {
  String? token = 'signed-in';

  @override
  Future<String?> readToken() async => token;
  @override
  Future<void> saveToken(String t) async => token = t;
  @override
  Future<void> clear() async => token = null;
}

void main() {
  testWidgets('catalogue → detail → Add → form → Save → "On your shelf"', (
    tester,
  ) async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    final prefs = SharedPreferencesAsync();
    final books = FakeBookRepository(delay: Duration.zero);
    final shelf = FakeShelfRepository(delay: Duration.zero);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<BookRepository>.value(value: books),
          ChangeNotifierProvider(
            create: (_) =>
                SettingsModel(prefs, dark: false, subject: BookSubject.fantasy),
          ),
          ChangeNotifierProvider(
            create: (_) => AuthModel(
              FakeAuthRepository(delay: Duration.zero),
              _MemoryStore(),
              signedIn: true,
            ),
          ),
          ChangeNotifierProvider(
            create: (_) => ProfileModel(prefs, Directory.systemTemp),
          ),
          ChangeNotifierProvider(
            create: (_) => CatalogueModel(books, subject: BookSubject.fantasy),
          ),
          ChangeNotifierProvider(create: (_) => ShelfModel(shelf)),
        ],
        child: const App(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('The Lord of the Rings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add to my shelf'));
    await tester.pumpAndSettle();
    expect(find.text('Add to shelf'), findsOneWidget, reason: 'form opened');

    final save = find.widgetWithText(FilledButton, 'Save');
    await tester.scrollUntilVisible(
      save,
      300,
      // the form's ListView — not the Scrollable inside a TextField
      scrollable: find
          .descendant(of: find.byType(Form), matching: find.byType(Scrollable))
          .first,
    );
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('On your shelf'), findsOneWidget);
    expect(shelf.calls['POST'], 1);
  });
}
