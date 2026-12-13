import 'package:http/http.dart' as http;

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'user.dart';

/// Screens ask for models and get models — or an [ApiException].
/// Never a Response, never a status code, never a Map.
class UserRepository {
  UserRepository(this._api);

  final ApiClient _api;

  Future<List<User>> getAll() async {
    final r = await _api.get(_api.uri('/users'));
    return _parse(r, 'users', (json) {
      return (json as List<dynamic>)
          .map((e) => User.fromJson(e as Map<String, dynamic>))
          .toList();
    });
  }

  Future<User> getById(int id) async {
    final r = await _api.get(_api.uri('/users/$id'));
    return _parse(
      r,
      'users/$id',
      (json) => User.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<User> create(User draft) async {
    final json = draft.toJson()..remove('id'); // the server assigns the id
    final r = await _api.post(_api.uri('/users'), json);
    if (r.statusCode != 201) {
      throw BadResponseException(
        'POST users: expected 201, got ${r.statusCode}',
      );
    }
    return _parse(
      r,
      'POST users',
      (json) => User.fromJson(json as Map<String, dynamic>),
    );
  }

  /// A cast that fails inside fromJson is a bad response, not a crash.
  T _parse<T>(http.Response r, String where, T Function(dynamic json) read) {
    final json = _api.decode(r);
    try {
      return read(json);
    } on TypeError catch (e) {
      throw BadResponseException('$where: $e');
    } on FormatException catch (e) {
      throw BadResponseException('$where: ${e.message}');
    }
  }
}
