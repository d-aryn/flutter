import '../../core/api/api_exception.dart';
import 'user.dart';
import 'user_repository.dart';

/// [UserRepository] from memory: two users, no network, no disk.
/// Used by the tests and by the demo mode in main.dart.
///
/// The users are built from JSON on purpose — the same fromJson the server's
/// answers go through, so a broken field here breaks the same way.
class FakeUserRepository implements UserRepository {
  FakeUserRepository({
    this.fail = false,
    this.delay = Duration.zero,
    List<Map<String, dynamic>>? json,
  }) : _json = json ?? _users;

  /// true → every call throws [NoConnectionException], like airplane mode.
  final bool fail;

  /// How long each call takes. Zero means no timer at all.
  final Duration delay;

  /// What the "server" sends: two real users unless a test passes its own.
  final List<Map<String, dynamic>> _json;

  var _nextId = 11;

  static const _users = <Map<String, dynamic>>[
    {
      'id': 1,
      'name': 'Leanne Graham',
      'username': 'Bret',
      'email': 'Sincere@april.biz',
      'address': {
        'street': 'Kulas Light',
        'suite': 'Apt. 556',
        'city': 'Gwenborough',
        'zipcode': '92998-3874',
        'geo': {'lat': '-37.3159', 'lng': '81.1496'},
      },
      'phone': '1-770-736-8031 x56442',
      'website': 'hildegard.org',
      'company': {
        'name': 'Romaguera-Crona',
        'catchPhrase': 'Multi-layered client-server neural-net',
      },
    },
    {
      'id': 2,
      'name': 'Ervin Howell',
      'username': 'Antonette',
      'email': 'Shanna@melissa.tv',
      'address': {
        'street': 'Victor Plains',
        'suite': 'Suite 879',
        'city': 'Wisokyburgh',
        'zipcode': '90566-7771',
        'geo': {'lat': '-43.9509', 'lng': '-34.4618'},
      },
      'phone': '010-692-6593 x09125',
      'website': 'anastasia.net',
      'company': {
        'name': 'Deckow-Crist',
        'catchPhrase': 'Proactive didactic contingency',
      },
    },
  ];

  Future<void> _call() async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (fail) throw const NoConnectionException();
  }

  @override
  Future<UsersResult> getAll() async {
    await _call();
    // Same contract as HttpUserRepository: a field of the wrong type is the
    // server breaking its promise → BadResponseException, never a crash.
    try {
      return (
        items: [for (final j in _json) User.fromJson(j)],
        fromCache: false,
      );
    } on TypeError catch (e) {
      throw BadResponseException('users: $e');
    }
  }

  @override
  Future<User> getById(int id) async {
    final all = (await getAll()).items;
    for (final u in all) {
      if (u.id == id) return u;
    }
    throw const NotFoundException();
  }

  @override
  Future<User> create(User draft) async {
    await _call();
    return User.fromJson({...draft.toJson(), 'id': _nextId++});
  }
}
