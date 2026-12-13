/// The only file that reads `--dart-define` values.
///
///     flutter run --dart-define=USE_FAKES=true
///     flutter run --dart-define-from-file=env/prod.json
abstract final class Env {
  /// dev / prod / fakes — shown on the About screen.
  static const name = String.fromEnvironment('ENV', defaultValue: 'dev');

  /// true → every repository is a Fake…, the app never touches the network.
  static const useFakes = bool.fromEnvironment('USE_FAKES');

  /// The public read-only catalogue (Open Library).
  static const catalogueHost = String.fromEnvironment(
    'CATALOGUE_HOST',
    defaultValue: 'openlibrary.org',
  );

  /// The sign-in server (dummyjson issues a real JWT).
  static const authHost = String.fromEnvironment(
    'AUTH_HOST',
    defaultValue: 'dummyjson.com',
  );

  /// The CRUD backend of the shelf (a MockAPI.io project).
  static const shelfHost = String.fromEnvironment(
    'SHELF_HOST',
    defaultValue: 'YOUR_PROJECT_ID.mockapi.io',
  );

  /// The resource path on [shelfHost].
  static const shelfPath = String.fromEnvironment(
    'SHELF_PATH',
    defaultValue: '/api/v1/shelf',
  );

  /// What the About screen calls "the host".
  static String get host => useFakes ? 'fakes (no network)' : shelfHost;
}
