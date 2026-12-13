import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/account/about_screen.dart';
import '../../features/account/auth_model.dart';
import '../../features/account/login_screen.dart';
import '../../features/account/settings_model.dart';
import '../../features/catalogue/book.dart';
import '../../features/catalogue/book_detail_screen.dart';
import '../../features/shelf/entry_form_args.dart';
import '../../features/shelf/entry_form_screen.dart';
import '../../features/shelf/shelf_entry.dart';
import 'home_shell.dart';
import 'routes.dart';

class App extends StatelessWidget {
  const App({super.key});

  static const _seed = Color(0xFF6B4E9B);

  @override
  Widget build(BuildContext context) {
    final dark = context.watch<SettingsModel>().dark;
    final signedIn = context.watch<AuthModel>().signedIn;
    return MaterialApp(
      title: 'Shelfie',
      debugShowCheckedModeBanner: false,
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(colorSchemeSeed: _seed),
      darkTheme: ThemeData(colorSchemeSeed: _seed, brightness: Brightness.dark),
      // the first screen depends on the stored token
      home: signedIn ? const HomeShell() : const LoginScreen(),
      onGenerateRoute: _route,
    );
  }

  /// Each route is typed with what it returns: `pushNamed<ShelfEntry>`
  /// casts the route to `Route<ShelfEntry?>`, so the form's route must be
  /// a `MaterialPageRoute<ShelfEntry>`, not `<Object?>`.
  static Route<Object?>? _route(RouteSettings s) => switch (s.name) {
    Routes.bookDetail => MaterialPageRoute<void>(
      settings: s,
      builder: (_) => BookDetailScreen(book: s.arguments as Book),
    ),
    Routes.entryForm => MaterialPageRoute<ShelfEntry>(
      settings: s,
      builder: (_) => EntryFormScreen(args: s.arguments as EntryFormArgs),
    ),
    Routes.about => MaterialPageRoute<void>(
      settings: s,
      builder: (_) => const AboutScreen(),
    ),
    _ => null,
  };
}
