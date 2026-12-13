import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import '../../core/api/json_parse.dart';
import '../../core/api/json_read.dart';
import 'auth_repository.dart';

/// dummyjson.com `/auth/login` — a real server that issues a real JWT.
class HttpAuthRepository implements AuthRepository {
  HttpAuthRepository(this._api);

  final ApiClient _api;

  @override
  Future<String> signIn({
    required String username,
    required String password,
  }) async {
    final r = await _api.post('/auth/login', {
      'username': username,
      'password': password,
      'expiresInMins': 60 * 24 * 30,
    });
    if (r.status != 200) {
      throw BadResponseException(
        'POST auth/login: expected 200, got ${r.status}',
      );
    }
    return parseJson(
      'auth/login',
      () => (r.json as Map<String, dynamic>).req<String>('accessToken'),
    );
  }
}
