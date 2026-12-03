import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// The one place that knows where the token lives: the iOS Keychain /
/// Android Keystore-backed storage. Never shared_preferences, never a log.
class SecureStore {
  SecureStore([this._storage = const FlutterSecureStorage()]);

  final FlutterSecureStorage _storage;

  static const _tokenKey = 'authToken';

  Future<void> saveToken(String token) =>
      _storage.write(key: _tokenKey, value: token);

  /// null when there is no token — or when the platform store can no longer
  /// decrypt it (Android after the lock screen was removed, a restored
  /// backup...). Either way: not signed in.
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
