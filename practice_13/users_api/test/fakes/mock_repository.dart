import 'package:http/testing.dart';
import 'package:users_api/core/api/api_client.dart';
import 'package:users_api/core/storage/secure_store.dart';
import 'package:users_api/features/users/http_user_repository.dart';
import 'package:users_api/features/users/user_repository.dart';
import 'package:users_api/features/users/users_cache.dart';

import 'fake_secure_store.dart';
import 'fake_users_cache.dart';

/// The real HttpUserRepository over a MockClient: every answer comes from
/// [h]. Nothing touches the network or the disk.
UserRepository repoWith(
  MockClientHandler h, {
  SecureStore? store,
  UsersCache? cache,
}) => HttpUserRepository(
  ApiClient(store ?? FakeSecureStore(), client: MockClient(h)),
  cache ?? FakeUsersCache(),
);
