import 'user.dart';

/// The list plus where it came from: the network or the saved file.
typedef UsersResult = ({List<User> items, bool fromCache});

/// The contract the model depends on. Screens ask for models and get
/// models — or an ApiException. Never a Response, never a status code,
/// never a Map. HttpUserRepository talks to the server; FakeUserRepository
/// answers from memory (tests, demo mode).
abstract interface class UserRepository {
  /// Fresh from the server, or the saved list when there is no connection.
  Future<UsersResult> getAll();

  Future<User> getById(int id);

  /// [draft]'s id is ignored: the server assigns one.
  Future<User> create(User draft);
}
