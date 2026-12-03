import 'dart:io';

import 'package:http/testing.dart';
import 'package:users_api/core/api/api_client.dart';
import 'package:users_api/core/storage/secure_store.dart';
import 'package:users_api/features/users/http_user_repository.dart';
import 'package:users_api/features/users/user_repository.dart';
import 'package:users_api/features/users/users_cache.dart';

import 'fake_secure_store.dart';

/// A real repository over a MockClient: every answer comes from [h].
/// The cache lives in [dir] (a temp dir) unless a [cache] is given.
UserRepository repoWith(
  MockClientHandler h, {
  required Directory dir,
  SecureStore? store,
  UsersCache? cache,
}) => HttpUserRepository(
  ApiClient(store ?? FakeSecureStore(), client: MockClient(h)),
  cache ?? UsersCache(directory: () async => dir),
);
