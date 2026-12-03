import 'dart:async';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/api/api_client.dart';
import 'core/storage/secure_store.dart';
import 'dev_checks.dart';
import 'features/auth/auth_model.dart';
import 'features/auth/login_screen.dart';
import 'features/profile/profile_model.dart';
import 'features/settings/settings_model.dart';
import 'features/users/user_repository.dart';
import 'features/users/users_cache.dart';
import 'features/users/users_model.dart';
import 'features/users/users_screen.dart';

/// Flip to true to run the Practice 11 console checks before runApp.
const _runDevChecks = false;

Future<void> main() async {
  // 1. the binding — before any plugin
  WidgetsFlutterBinding.ensureInitialized();

  // 2. the disk — everything the first frame depends on
  final prefs = SharedPreferencesAsync();
  final dark = await prefs.getBool(SettingsModel.darkKey) ?? false;
  final city = await prefs.getString(SettingsModel.cityKey); // String?
  final email = await prefs.getString(SettingsModel.emailKey); // String?

  final store = SecureStore();
  final token = await store.readToken(); // String?

  final documents = await getApplicationDocumentsDirectory();
  final avatar = await ProfileModel.readAvatar(prefs, documents);

  // the composition root: the only place that says http.Client()
  final api = ApiClient(http.Client(), store);
  final repo = UserRepository(api, UsersCache());

  if (_runDevChecks) {
    checkModel();
    await checkRepository(repo);
  }

  // 3. runApp
  runApp(
    MultiProvider(
      providers: [
        Provider<SecureStore>.value(value: store),
        ChangeNotifierProvider(
          create: (_) =>
              SettingsModel(prefs, dark: dark, city: city, email: email),
        ),
        ChangeNotifierProvider(create: (_) => AuthModel(store, token: token)),
        ChangeNotifierProvider(
          create: (_) => ProfileModel(prefs, documents, avatar: avatar),
        ),
        ChangeNotifierProvider(
          create: (_) {
            final users = UsersModel(repo);
            if (token != null) unawaited(users.load());
            return users;
          },
        ),
      ],
      child: const App(),
    ),
  );
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = context.watch<SettingsModel>().dark;
    final signedIn = context.watch<AuthModel>().signedIn;
    return MaterialApp(
      title: 'Users API',
      debugShowCheckedModeBanner: false,
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.dark,
      ),
      home: signedIn ? const UsersScreen() : const LoginScreen(),
    );
  }
}
