import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// The one place that knows where the token lives: Keychain / Keystore.
/// Never shared_preferences, never a log.
class SecureStore {
  SecureStore([this._storage = const FlutterSecureStorage()]);

  final FlutterSecureStorage _storage;

  static const _tokenKey = 'authToken';

  Future<void> saveToken(String token) =>
      _storage.write(key: _tokenKey, value: token);

  /// null = not signed in (or the platform can no longer decrypt it).
  Future<String?> readToken() async {
    try {
      return await _storage.read(key: _tokenKey);
    } on PlatformException {
      await clear();
      return null;
    }
  }

  Future<void> clear() => _storage.delete(key: _tokenKey);
}
