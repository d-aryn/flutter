import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/core/storage/secure_store.dart';
import 'package:reading_tracker/features/account/auth_model.dart';
import 'package:reading_tracker/features/account/fake_auth_repository.dart';

class _MemoryStore implements SecureStore {
  String? token;

  @override
  Future<String?> readToken() async => token;
  @override
  Future<void> saveToken(String t) async => token = t;
  @override
  Future<void> clear() async => token = null;
}

void main() {
  test('sign in stores the token; sign out deletes it', () async {
    final store = _MemoryStore();
    final m = AuthModel(
      FakeAuthRepository(delay: Duration.zero),
      store,
      signedIn: false,
    );

    expect(await m.signIn('emilys', 'emilyspass'), isTrue);
    expect(m.signedIn, isTrue);
    expect(store.token, isNotNull);

    await m.signOut();
    expect(m.signedIn, isFalse);
    expect(store.token, isNull);
  });

  test('wrong password: the server error, no token', () async {
    final store = _MemoryStore();
    final m = AuthModel(
      FakeAuthRepository(delay: Duration.zero),
      store,
      signedIn: false,
    );
    expect(await m.signIn('emilys', 'wrong-one'), isFalse);
    expect(m.error, isA<BadRequestException>());
    expect(store.token, isNull);
  });
}
