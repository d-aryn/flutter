import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:users_api/features/profile/profile_model.dart';
import 'package:users_api/features/settings/settings_model.dart';
import 'package:users_api/features/users/users_model.dart';
import 'package:users_api/features/users/users_screen.dart';

import '../../fakes/fake_user_repository.dart';

void main() {
  // settings and profile in memory: no disk, no plugins
  setUp(
    () => SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty(),
  );

  testWidgets('shows the offline view and Retry', (tester) async {
    // the fake takes 100 ms, so "loading" is a state we can see
    const delay = Duration(milliseconds: 100);
    final model = UsersModel(FakeUserRepository(fail: true, delay: delay));
    final prefs = SharedPreferencesAsync();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => SettingsModel(prefs, dark: false),
          ),
          ChangeNotifierProvider(
            create: (_) => ProfileModel(prefs, Directory.systemTemp),
          ),
          ChangeNotifierProvider.value(value: model),
        ],
        child: const MaterialApp(home: UsersScreen()),
      ),
    );
    final loaded = model.load();
    await tester.pump(delay);
    await loaded;
    await tester.pump();

    expect(find.text('No connection'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pump(delay); // let the retry fail too: no timer left behind
    expect(find.text('No connection'), findsOneWidget);
  });
}
