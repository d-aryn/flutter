import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:users_api/features/auth/auth_model.dart';
import 'package:users_api/features/auth/login_exception.dart';

import '../../fakes/fake_secure_store.dart';

void main() {
  // The fake server answers after one second: fakeAsync moves the clock,
  // so the test does not wait for it.
  test('AuthModel: 8+ chars → token saved; logout clears it', () {
    fakeAsync((async) {
      final store = FakeSecureStore();
      final auth = AuthModel(store);
      expect(auth.signedIn, isFalse);

      Object? error;
      auth.login('a@b.kz', 'short').catchError((Object e) => error = e);
      async.elapse(const Duration(seconds: 1));
      expect(error, isA<LoginException>());
      expect(store.token, isNull);

      auth.login('a@b.kz', '12345678');
      async.elapse(const Duration(seconds: 1));
      expect(auth.signedIn, isTrue);
      expect(store.token, 'tok_${'a@b.kz'.hashCode}');

      auth.logout();
      async.flushMicrotasks();
      expect(auth.signedIn, isFalse);
      expect(store.token, isNull);
    });
  });
}
