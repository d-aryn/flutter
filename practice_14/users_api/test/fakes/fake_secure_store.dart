import 'package:users_api/core/storage/secure_store.dart';

/// In-memory stand-in for the Keychain / Keystore.
class FakeSecureStore implements SecureStore {
  String? token;

  @override
  Future<void> saveToken(String t) async => token = t;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> clear() async => token = null;
}
