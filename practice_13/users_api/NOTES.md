# Practice 13 — Where Things Go · NOTES

Dependencies point down: screens watch models, models use repositories,
repositories touch the world — and never up.

## Level 1 — feature-first, one move per commit

`git log --oneline -- practice_13` reads as the list of moves. Before the first
move: `flutter analyze` → no issues, `flutter test` → +14 (the Practice 12
tests, all in one `test/repository_test.dart`).

`tool/check_layers.sh` found one violation on its first run: `lib/main.dart`
imported `package:http` to say `http.Client()`. Fixed by moving the default
client into `ApiClient` (`client ?? http.Client()`); tests still hand in a
`MockClient`.

**Break it on purpose.** `import 'package:http/http.dart' as http;` added to
`users_screen.dart`:

```
$ flutter analyze        # only an unused_import warning — it compiles, it runs
$ tool/check_layers.sh
lib/features/users/users_screen.dart
```

The compiler has no opinion about layers — the script does. Import removed,
the script prints nothing again.

## Level 2 — interfaces and fakes

```
$ grep -rn "HttpUserRepository(" lib/
lib/main.dart:38:  final UserRepository repo = HttpUserRepository(api, UsersCache());
```

(The constructor is declared as `HttpUserRepository.new(...)` so that the
declaration itself does not match the grep.)

Swapping the comment in `main.dart` to `FakeUserRepository()` compiles (three
unused warnings, no errors) and starts with two users and no network.

**The arrange step.** Against a model that builds its own repository
(`final _repo = UserRepository(ApiClient(http.Client(), SecureStore()), UsersCache())`
inside `UsersModel`), the first line of "load → NoConnection sets error" that
cannot be written is the arrange step: there is no way to hand the model a
repository that fails, so the test can only hope the real network is down.
