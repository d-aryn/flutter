import 'package:flutter_test/flutter_test.dart';
import 'package:users_api/features/auth/auth_model.dart';
import 'package:users_api/features/auth/login_exception.dart';

import '../../fakes/fake_secure_store.dart';

void main() {
  test('AuthModel: 8+ chars → token saved; logout clears it', () async {
    final store = FakeSecureStore();
    final auth = AuthModel(store);
    expect(auth.signedIn, isFalse);
    await expectLater(
      auth.login('a@b.kz', 'short'),
      throwsA(isA<LoginException>()),
    );
    expect(store.token, isNull);
    await auth.login('a@b.kz', '12345678');
    expect(auth.signedIn, isTrue);
    expect(store.token, 'tok_${'a@b.kz'.hashCode}');
    await auth.logout();
    expect(auth.signedIn, isFalse);
    expect(store.token, isNull);
  });
}
