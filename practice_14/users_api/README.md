# users_api — Practice 13: Where Things Go

The users app from Practices 11–12, rearranged so that every file has a place,
every model has a seam to test through, and every rule has a test.
No new screens; see [NOTES.md](NOTES.md) for each level.

**The rule:** dependencies point down — screens watch models, models use
repositories, repositories touch the world — and never up.

```
lib/
  main.dart                    composition root: ApiClient → HttpUserRepository → UsersModel → MultiProvider
  core/
    api/                       ApiClient (the only http.Client), ApiException (sealed)
    storage/secure_store.dart
    links/open_link.dart
  features/
    users/                     user.dart, user_repository.dart (interface),
                               http_user_repository.dart, fake_user_repository.dart,
                               users_cache.dart, users_model.dart, screens,
                               widgets/ (header, filter, empty, error, list, tile…)
    auth/  settings/  profile/
test/                          mirrors lib/
  core/api/  features/{auth,users}/
  fakes/                       FakeUserRepository, FakeUsersCache, FakeSecureStore, repoWith(MockClient)
  fixtures/user1_json.dart
tool/
  check_layers.sh              the layer rule as two greps — prints nothing when it holds
  build_lengths.sh             every build() by length
```

## Run

```
flutter pub get
flutter test               # offline, no emulator
tool/check_layers.sh       # prints nothing
```

Demo mode (no network, two users, instantly): in `lib/main.dart` swap the
`HttpUserRepository(...)` line for the commented `FakeUserRepository()` line.

## Quality checklist

```
$ flutter analyze
Analyzing users_api...                                          
No issues found! (ran in 2.3s)

$ dart format .
Formatted 49 files (0 changed) in 0.07 seconds.

$ flutter test
00:01 +23: All tests passed!

$ tool/check_layers.sh
(nothing)
```
