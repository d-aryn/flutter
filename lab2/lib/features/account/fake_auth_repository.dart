import '../../core/api/api_exception.dart';
import 'auth_repository.dart';

/// Offline sign-in: the same pair as dummyjson, so the hint on the login
/// screen is true in both modes.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.delay = const Duration(milliseconds: 400)});

  final Duration delay;
  ApiException? failWith;

  static const username = 'emilys';
  static const password = 'emilyspass';

  @override
  Future<String> signIn({
    required String username,
    required String password,
  }) async {
    await Future<void>.delayed(delay);
    if (failWith case final e?) throw e;
    if (username != FakeAuthRepository.username ||
        password != FakeAuthRepository.password) {
      throw const BadRequestException(400, 'Invalid credentials');
    }
    return 'fake-token-for-$username';
  }
}
