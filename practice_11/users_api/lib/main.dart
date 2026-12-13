import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import 'core/api/api_client.dart';
import 'dev_checks.dart';
import 'features/users/user_repository.dart';
import 'features/users/users_model.dart';
import 'features/users/users_screen.dart';

/// Flip to true to run the Level 2 / Level 3 console checks before runApp.
const _runDevChecks = false;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // the composition root: the only place that says http.Client()
  final repo = UserRepository(ApiClient(http.Client()));

  if (_runDevChecks) {
    checkModel();
    await checkRepository(repo);
  }

  runApp(
    ChangeNotifierProvider(
      create: (_) => UsersModel(repo)..load(),
      child: const App(),
    ),
  );
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Users API',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      home: const UsersScreen(),
    );
  }
}
