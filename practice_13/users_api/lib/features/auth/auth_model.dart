import 'package:flutter/foundation.dart';

import '../../core/storage/secure_store.dart';

class LoginException implements Exception {
  const LoginException(this.message);
  final String message;

  @override
  String toString() => 'LoginException($message)';
}

/// Signed in == a token exists. The token itself stays private: the
/// ApiClient reads it from [SecureStore] when it builds headers.
class AuthModel extends ChangeNotifier {
  AuthModel(this._store, {this._token});

  final SecureStore _store;
  String? _token;
  bool busy = false;

  bool get signedIn => _token != null;

  /// The fake server: any password of 8+ characters is accepted after
  /// one second and the "server" answers with `tok_<hash of email>`.
  Future<void> login(String email, String password) async {
    if (busy) return;
    busy = true;
    notifyListeners();
    try {
      await Future<void>.delayed(const Duration(seconds: 1));
      if (password.length < 8) {
        throw const LoginException('Wrong email or password');
      }
      final token = 'tok_${email.hashCode}';
      await _store.saveToken(token);
      _token = token;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _store.clear();
    _token = null;
    notifyListeners();
  }
}
