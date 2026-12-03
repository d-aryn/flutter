import 'package:users_api/features/users/user.dart';
import 'package:users_api/features/users/users_cache.dart';

/// No disk: real file I/O never completes inside fakeAsync.
class EmptyUsersCache implements UsersCache {
  @override
  Future<void> save(List<User> list) async {}

  @override
  Future<List<User>?> load() async => null;
}
