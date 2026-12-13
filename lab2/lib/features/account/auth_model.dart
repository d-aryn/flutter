import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import '../../core/storage/secure_store.dart';
import 'auth_repository.dart';

/// Signed in or not. The token itself is never kept here — only whether
/// one is stored.
class AuthModel extends ChangeNotifier {
  AuthModel(this._repo, this._store, {required this._signedIn});

  final AuthRepository _repo;
  final SecureStore _store;

  bool _signedIn;
  bool busy = false;
  ApiException? error;

  bool get signedIn => _signedIn;

  /// One request at a time; true when signed in.
  Future<bool> signIn(String username, String password) async {
    if (busy) return false;
    busy = true;
    error = null;
    notifyListeners();
    try {
      final token = await _repo.signIn(username: username, password: password);
      await _store.saveToken(token);
      _signedIn = true;
      return true;
    } on ApiException catch (e) {
      error = e;
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    await _store.clear();
    _signedIn = false;
    notifyListeners();
  }
}
