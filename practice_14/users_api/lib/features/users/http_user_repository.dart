import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'user.dart';
import 'user_repository.dart';
import 'users_cache.dart';

/// [UserRepository] over the real API, with the last good list on disk.
class HttpUserRepository implements UserRepository {
  // Declared as .new on purpose: the grep for a call of this constructor
  // must find one line in lib/ — main.dart, the composition root.
  // ignore: unnecessary_constructor_name
  HttpUserRepository.new(this._api, this._cache);

  final ApiClient _api;
  final UsersCache _cache;

  /// Fresh from the server (and saved), or the last good list when there is
  /// no connection. Nothing saved either → the NoConnectionException goes on.
  @override
  Future<UsersResult> getAll() async {
    try {
      final fresh = await _fetch();
      await _cache.save(fresh);
      return (items: fresh, fromCache: false);
    } on NoConnectionException {
      final saved = await _cache.load();
      if (saved == null) rethrow;
      return (items: saved, fromCache: true);
    }
  }

  Future<List<User>> _fetch() async {
    final json = await _api.getJson(_api.uri('/users'));
    return _parse(json, 'users', (json) {
      return (json as List<dynamic>)
          .map((e) => User.fromJson(e as Map<String, dynamic>))
          .toList();
    });
  }

  @override
  Future<User> getById(int id) async {
    final json = await _api.getJson(_api.uri('/users/$id'));
    return _parse(
      json,
      'users/$id',
      (json) => User.fromJson(json as Map<String, dynamic>),
    );
  }

  @override
  Future<User> create(User draft) async {
    final body = draft.toJson()..remove('id'); // the server assigns the id
    final r = await _api.postJson(_api.uri('/users'), body);
    if (r.status != 201) {
      throw BadResponseException('POST users: expected 201, got ${r.status}');
    }
    return _parse(
      r.json,
      'POST users',
      (json) => User.fromJson(json as Map<String, dynamic>),
    );
  }

  /// A cast that fails inside fromJson is a bad response, not a crash.
  T _parse<T>(dynamic json, String where, T Function(dynamic json) read) {
    try {
      return read(json);
    } on TypeError catch (e) {
      throw BadResponseException('$where: $e');
    } on FormatException catch (e) {
      throw BadResponseException('$where: ${e.message}');
    }
  }
}
