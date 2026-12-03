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

## Level 3 — the tests

| file | what it proves |
|---|---|
| `test/features/users/user_test.dart` | user 1 parses (name, city, `lat` is a `double`); `"id": "1"` → `TypeError`; numeric `lat` → `TypeError`; round-trip |
| `test/features/users/users_model_test.dart` | `load` with `FakeUserRepository()` → 2 items, not loading, no error; `fail: true` → `NoConnectionException`; one POST at a time; retry after an error |
| `test/features/users/user_repository_test.dart` | `MockClient`: 404 → `NotFound`, 500 → `Server`, `SocketException('down')` → `NoConnection`, 401, offline cache, bad JSON, numeric `lat`, the 10 s timeout on a fake clock |
| `test/features/users/users_screen_test.dart` | the widget test: offline view, Retry, spinner |
| `test/core/api/api_client_test.dart`, `test/features/auth/auth_model_test.dart`, `test/features/users/users_cache_test.dart` | headers + `Uri.https`; login/logout on a fake clock; the disk cache round-trip |

No test touches the network (`MockClient`, fakes), the clock (`fakeAsync` for the
timeout and for the one-second fake login) or real app storage (`FakeUsersCache`
in memory). The one exception is `users_cache_test.dart`: it is the test *of*
the disk adapter, so it writes to a fresh `Directory.systemTemp` folder and
deletes it in `tearDown`.

**Break it on purpose.** `on ApiException catch (e) { error = e; }` →
`catch (e) {}` in `UsersModel.load`:

```
00:00 +1 -1: UsersModel.load NoConnection sets error [E]
  Expected: <Instance of 'NoConnectionException'>
    Actual: <null>
     Which: is not an instance of 'NoConnectionException'

  package:matcher                                     expect
  package:flutter_test/src/widget_tester.dart 473:18  expect
  test/features/users/users_model_test.dart 28:7      main.<fn>.<fn>
```

The name of the test, Expected, Actual, and the line of the `expect`. (The
older "stores the error and recovers on retry" test went red too, at line 60.)
Model restored → green.

## Level 4 — widgets, not methods

A widget can do four things a `_buildX()` method cannot: be `const` (so a
parent rebuild skips it), have its own `BuildContext` and rebuild scope (only
it rebuilds when what it watches changes), show up by name in DevTools and the
rebuild tracker, and be found and tested on its own with `find.byType`.

`users_screen.dart` went from 278 lines to 24: `UsersAppBar` (header),
`CityFilterChip` (filter row), `UsersEmptyView` (empty state),
`UsersErrorView` (error view), `UsersBody`, `UserList`, `UserTile`, all in
`features/users/widgets/`. `tool/build_lengths.sh` lists every `build()` by
length; the longest is 59 (`user_detail_screen.dart`, after
`CopyTokenTile` moved out; `settings_screen.dart` lost `CityFilterField`).

**Break it on purpose.** `'Retry'` → `'Try again'` in `MessageView`:

```
The following TestFailure was thrown running a test:
Expected: exactly one matching candidate
  Actual: _TextWidgetFinder:<Found 0 widgets with text "Retry": []>
   Which: means none were found but one was expected
```

The screen changed and something noticed. Changed back.

## Level 5 — reading a trace

Planted: in `FakeUserRepository`, user 1's `"lat": "-37.3159"` became
`"lat": -37.3159` (a number). Running `UsersModel(FakeUserRepository()).load()`:

```
type 'double' is not a subtype of type 'String' in type cast      ← 1. the message
#0      new Geo.fromJson (package:users_api/features/users/user.dart:11:35)   ← 2. my first frame
#1      new Address.fromJson (package:users_api/features/users/user.dart:41:14)
#2      new User.fromJson (package:users_api/features/users/user.dart:87:24)
#3      FakeUserRepository.getAll (package:users_api/features/users/fake_user_repository.dart:71:44)
<asynchronous suspension>
#4      UsersModel.load (package:users_api/features/users/users_model.dart:25:17)  ← 3. the path ends in the model
<asynchronous suspension>
#5      main.<anonymous closure> (file:///…/test/tmp_trace/trace_test.dart:9:7)
<asynchronous suspension>
#6 … #8 package:test_api frames — not mine, not read
```

1. **The message**: a `double` arrived where the code claimed a `String`:
   an `as String` cast that lied.
2. **The first frame**: `user.dart` line 11, column 35 — `json['lat'] as String`
   inside `Geo.fromJson`.
3. **The path**: `Geo` ← `Address` ← `User.fromJson` ← the repository's
   `getAll` ← `<asynchronous suspension>` (the `await` in between) ←
   `UsersModel.load`, line 25, `await _repo.getAll()`. The model only catches
   `ApiException`, so a `TypeError` went straight past it: a crash.

**The data that went in**: field `address.geo.lat` of user 1 (Leanne Graham,
id 1) — `-37.3159` as a JSON number instead of the string `"-37.3159"`.

(Captured by running the model against the planted fake under `flutter test`
with the raw `StackTrace` printed — the frames from #0 to #4 are the app's own
path: `main.dart` → `UsersModel.load` → the repository → `fromJson`.)

**Why #0 is the right place to throw and the wrong place to fix**: `Geo.fromJson`
is exactly where the claim "lat is a String" is checked, so it must fail loudly
there — but it cannot know whether to retry, show an error or log a bug
report; the repository, which owns the contract with the server, turns it into
`BadResponseException` and the screen shows the generic error instead of
crashing.

**Reproduced, then fixed.** `user_test.dart`: `Geo.fromJson({'lat': -37.3159, …})`
throws `TypeError`. `user_repository_test.dart`, group "lat as a number":
`HttpUserRepository` → `BadResponseException` (green from the start — its
`_parse` has mapped `TypeError` since Practice 11), `FakeUserRepository` →
red on first run:

```
Expected: throws <Instance of 'BadResponseException'>
  Actual: <Instance of 'Future<({bool fromCache, List<User> items})>'>
   Which: threw _TypeError:<type 'double' is not a subtype of type 'String' in type cast>
```

The fake now maps a `TypeError` to `BadResponseException('users: …')` the same
way the real repository does. Green. The fake's data is back to strings.

`print`: none left in `lib/` (the Practice 11 `debugPrint`s went with
`dev_checks.dart`); `ApiClient` logs with `log(…, name: 'api')`; `avoid_print`
is set explicitly in `analysis_options.yaml`.

## On the simulator (iPhone 16e, iOS)

- **Demo mode**: with `FakeUserRepository()` swapped in, the app opened
  straight on two users (Leanne Graham, Ervin Howell), no network. Swapped back:
  `HttpUserRepository` loads the ten users from the server.
- **Track widget rebuilds** (the DevTools toggle,
  `ext.flutter.inspector.trackRebuildDirtyWidgets`), then `UsersModel.load()`:
  one frame rebuilt `UsersBody` and only its subtree — `RefreshIndicator`,
  `UserList`, `ListView`, 2× `UserTile` (each with its `ListTile`,
  `CircleAvatar`, `Text`s). `UsersAppBar`, `ProfileIcon` and the
  "New user" button did not rebuild: they do not watch `UsersModel`.
- `flutter test` with the internet blocked (macOS `sandbox-exec`, outbound
  network denied except localhost; `curl` to the API fails inside it):
  `+23: All tests passed!`, 4.4 s.
- On **macOS desktop** sign-in fails with `PlatformException(-34018, A required
  entitlement isn't present)` from `FlutterSecureStorage.write`: the Keychain
  needs a signed build with the keychain entitlement there. Not a Practice 13
  change — the app targets iOS/Android.
