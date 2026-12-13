import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/api/api_client.dart';
import 'core/api/http_client_factory.dart';
import 'core/app/app.dart';
import 'core/env.dart';
import 'core/storage/secure_store.dart';
import 'features/account/auth_model.dart';
import 'features/account/auth_repository.dart';
import 'features/account/fake_auth_repository.dart';
import 'features/account/http_auth_repository.dart';
import 'features/account/profile_model.dart';
import 'features/account/settings_model.dart';
import 'features/catalogue/book_cache.dart';
import 'features/catalogue/book_repository.dart';
import 'features/catalogue/catalogue_model.dart';
import 'features/catalogue/fake_book_repository.dart';
import 'features/catalogue/http_book_repository.dart';
import 'features/shelf/fake_shelf_repository.dart';
import 'features/shelf/http_shelf_repository.dart';
import 'features/shelf/shelf_model.dart';
import 'features/shelf/shelf_repository.dart';

typedef Repositories = ({
  AuthRepository auth,
  BookRepository books,
  ShelfRepository shelf,
});

/// The composition root — the only file that names an Http… or Fake…
/// class. `--dart-define=USE_FAKES=true` swaps every repository.
Repositories _repositories(SecureStore store) {
  if (Env.useFakes) {
    return (
      auth: FakeAuthRepository(),
      books: FakeBookRepository(),
      shelf: FakeShelfRepository(),
    );
  }
  final client = createHttpClient();
  return (
    // the catalogue and the sign-in never get the token: no store
    auth: HttpAuthRepository(ApiClient(client, host: Env.authHost)),
    books: HttpBookRepository(
      ApiClient(client, host: Env.catalogueHost),
      BookCache(),
    ),
    shelf: HttpShelfRepository(
      ApiClient(client, host: Env.shelfHost, store: store),
      path: Env.shelfPath,
    ),
  );
}

Future<void> main() async {
  // 1. the binding — before any plugin
  WidgetsFlutterBinding.ensureInitialized();

  // 2. everything the first frame depends on — before runApp
  final prefs = SharedPreferencesAsync();
  final settings = await SettingsModel.load(prefs);
  final store = SecureStore();
  final signedIn = await store.readToken() != null;
  final documents = await getApplicationDocumentsDirectory();
  final avatar = await ProfileModel.readAvatar(prefs, documents);

  final repos = _repositories(store);

  // 3. runApp
  runApp(
    MultiProvider(
      providers: [
        Provider<BookRepository>.value(value: repos.books),
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider(
          create: (_) => AuthModel(repos.auth, store, signedIn: signedIn),
        ),
        ChangeNotifierProvider(
          create: (_) => ProfileModel(prefs, documents, avatar: avatar),
        ),
        ChangeNotifierProvider(
          create: (_) => CatalogueModel(repos.books, subject: settings.subject),
        ),
        ChangeNotifierProvider(create: (_) => ShelfModel(repos.shelf)),
      ],
      child: const App(),
    ),
  );
}
