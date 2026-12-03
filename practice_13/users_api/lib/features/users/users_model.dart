import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'user.dart';
import 'user_repository.dart';

class UsersModel extends ChangeNotifier {
  UsersModel(this._repo);

  final UserRepository _repo;

  List<User> items = const [];
  ApiException? error;

  /// true when [items] is the saved list because the network is gone.
  bool fromCache = false;
  bool loading = false;
  bool saving = false;

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final r = await _repo.getAll();
      items = r.items;
      fromCache = r.fromCache;
    } on ApiException catch (e) {
      error = e;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  /// Sends one POST; a second call while in flight is ignored.
  /// Errors are rethrown so the form can show a SnackBar and stay open.
  Future<bool> add({
    required String name,
    required String username,
    required String email,
  }) async {
    if (saving) return false;
    saving = true;
    notifyListeners();
    try {
      final created = await _repo.create(
        User(
          id: 0,
          name: name,
          username: username,
          email: email,
          phone: '',
          address: const Address(
            street: '',
            suite: '',
            city: '',
            zipcode: '',
            geo: Geo(lat: 0, lng: 0),
          ),
          company: (name: '', catchPhrase: ''),
        ),
      );
      items = [created, ...items];
      return true;
    } finally {
      saving = false;
      notifyListeners();
    }
  }
}
