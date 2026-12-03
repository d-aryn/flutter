# Practice 12 — Survive a Restart · NOTES

Three places to keep things:
**shared_preferences** for settings, **secure storage** for anything that lets
someone be you, **a file in Documents** for data — and Temporary is temporary.

## Level 1 — six package verdicts (checked 25 Nov 2026)

Order: publisher → last release → platforms → pub points → open issues vs. recent commits → dependencies → licence.

| package | verdict |
|---|---|
| `shared_preferences` 2.5.6 | Verified publisher flutter.dev, released October 2026, all six platforms, 160/160 points, 16 open issues in flutter/flutter against daily commits in flutter/packages, depends only on its own federated platform packages, BSD-3-Clause. |
| `flutter_secure_storage` 11.2.0 | Verified publisher steenbakker.dev (one maintainer, not Google), released September 2026, all six platforms, 160/160 points, 27 open issues+PRs with a commit today, depends on its own platform packages + `meta`, BSD-3-Clause. |
| `path_provider` 2.1.6 | Verified publisher flutter.dev, released June 2026, five platforms (no web — there is no file system there), 160/160 points, 22 open issues against daily commits, only its own platform packages, BSD-3-Clause. |
| `image_picker` 1.2.4 | Verified publisher flutter.dev, released October 2026, all six platforms, 160/160 points, 87 open issues against daily commits, only its own platform packages, Apache-2.0 + BSD-3-Clause. |
| `permission_handler` 13.0.2 | Verified publisher baseflow.com (a company, not Google), released September 2026, Android/iOS/Windows/web (no macOS/Linux), 160/160 points, 158 open issues — the most of the six — but last commit 6 Nov 2026, own platform packages + `meta`, MIT. |
| `url_launcher` 6.3.3 | Verified publisher flutter.dev, released October 2026, all six platforms, 160/160 points, 34 open issues against daily commits, only its own platform packages, BSD-3-Clause. |

All six are *federated plugins*: the app package is a thin API, the real code is
in `<name>_android`, `<name>_ios`/`_foundation`/`_darwin`, `<name>_web`, …

### One command, the carets it wrote

```
flutter pub add shared_preferences flutter_secure_storage path_provider image_picker permission_handler url_launcher
```

```yaml
shared_preferences: ^2.5.6
flutter_secure_storage: ^11.2.0
path_provider: ^2.1.6
image_picker: ^1.2.4
permission_handler: ^13.0.2
url_launcher: ^6.3.3
```

`pubspec.lock` → `http`: **version "1.6.0"** (pubspec says `http: ^1.6.0`).

### What a caret accepts

`^1.2.0` means `>=1.2.0 <2.0.0`.
- **accepts** 1.2.0, 1.2.5, 1.3.0, 1.6.0, 1.99.0 — same major, so by semver no breaking changes;
- **refuses** 1.1.9 (older than the floor) and 2.0.0 (a new major is allowed to break the API).

For a `0.x` package the caret is tighter: `^0.3.5` means `>=0.3.5 <0.4.0`.

### Why `pubspec.lock` is committed for an app

The caret is a *range*; the lock is the *exact* version pub picked, with a
sha256 for every package. Committing it means the teacher, CI and me in a month
get byte-for-byte the same dependencies, so "works on my machine" is
reproducible. (A *library* package does not commit it — its users resolve their
own versions.)

### `flutter pub outdated`

```
Package Name    Current  Upgradable  Resolvable  Latest
cupertino_icons *1.0.9   *1.0.9      2.0.0       2.0.0
cross_file      *0.3.5+5 *0.3.5+5    *0.3.5+5    0.4.0
shared_preferences_foundation *2.5.7  2.6.2  2.6.2  2.6.2
```

- `cupertino_icons` could be 2.0.0 but my constraint `^1.0.8` refuses a new
  major — pub never crosses a major on its own (`pub upgrade --major-versions` would).
- `cross_file` 0.4.0 is not even *resolvable*: `image_picker` (via
  `image_picker_platform_interface`) still requires `^0.3.x`.
- `shared_preferences_foundation` 2.6.2 is allowed but not taken: the lock
  pins 2.5.7 until I run `flutter pub upgrade`.

### Breaking it on purpose

`http: ^1.6.0` → `http: 1.2.0` (no caret), `flutter pub get`:

```
permission_handler_html >=0.1.3 depends on web >=0.5.1 <2.0.0 and
http >=1.1.2 <1.2.1 depends on web >=0.3.0 <0.5.0,
permission_handler ^13.0.2 is incompatible with http >=1.1.2 <1.2.1.
version solving failed.
```

So an exact pin is even stricter than "pub outdated shows everything newer as
unavailable": today `http 1.2.0` cannot coexist with `permission_handler` at
all, and pub refused to touch `pubspec.lock`. With an exact pin that resolves
(`http: 1.6.0`) the lock holds exactly 1.6.0 and nothing newer may ever be
picked. Caret put back: `http: ^1.6.0`.

## Level 2 — settings before the first frame

`main()`: `WidgetsFlutterBinding.ensureInitialized()` → `await prefs.getBool('darkMode') ?? false`,
`await prefs.getString('cityFilter')` (a `String?`, null = all cities) → `runApp`.
`SettingsModel.setDark` sets the field, `notifyListeners()`, *then*
`await _prefs.setBool(...)`; `setCity(null)` removes the key.

Breaking it: reading `getBool` inside `SettingsModel` after construction (default
`false`) gives one light frame, then dark — the disk answers after the first
frame. Reading in `main()` before `runApp` means the very first frame is
already dark.

## Level 3 — where a token must not go

`prefs.setString('token', …)` would put the token in plain text in the app folder:
- **Android**: `/data/data/kz.daryn.users_api/shared_prefs/FlutterSharedPreferences.xml`
  (the legacy API) or `/data/data/kz.daryn.users_api/files/datastore/FlutterSharedPreferences.preferences_pb`
  (`SharedPreferencesAsync`, DataStore) — no encryption either way.
- **iOS**: `Library/Preferences/<bundle id>.plist` (NSUserDefaults) inside the app container.

Who can read it: **a backup** (Android Auto Backup / `adb backup`, an unencrypted
Finder/iTunes backup), **root / jailbreak**, **a cable** (`adb shell run-as` on a
debuggable build, or file tools on a backup). With the token they *are* me —
no password needed.

`flutter_secure_storage` keeps it in the **iOS Keychain** / encrypted with a key
from the **Android Keystore**. The two platform surprises:
1. **iOS**: Keychain items **survive uninstalling the app**. Reinstall → the old
   token is still there → the app opens "signed in". (Fix if needed: a
   `firstRun` flag in prefs — prefs *are* deleted on uninstall — and `clear()`
   the store when it is missing.)
2. **Android**: removing the **lock screen** (or changing biometrics) can
   **invalidate the Keystore key**, so the stored value can no longer be
   decrypted and `read` throws. `SecureStore.readToken()` catches the
   `PlatformException`, clears, and returns null → the user simply signs in again.

The token is never printed: `ApiClient` logs method/url/status/size only. The
debug-only "Copy token to clipboard" tile on the user detail screen proves the
header without logging it.

## Level 4 — offline list

`users.json` in `getApplicationDocumentsDirectory()`. `getAll()` saves on
success, returns the saved list with `fromCache: true` on
`NoConnectionException`, rethrows when nothing was ever saved → the honest
Offline screen. Server errors (5xx, 404, bad JSON) are **not** hidden by the
cache — only "no connection" is.

Breaking it: with `getTemporaryDirectory()` and *Settings → Apps → Storage →
Clear cache*, the file is gone, reopening offline shows the Offline screen, no
error — the OS kept the promise the directory's name made.

## Level 5 — permissions

The camera is asked for at the tap on **Take photo**, never in `initState`.
All `PermissionStatus` values are handled: `granted` / `limited` /
`provisional` → pick; `denied` → SnackBar; `restricted` → SnackBar;
`permanentlyDenied` → my own dialog → `openAppSettings()`.

**Android** (11+): tap → Don't allow (`denied`); tap → Don't allow again
(`permanentlyDenied`); third tap → no system dialog, my dialog at once,
"Open settings" lands in the app's page.

**iOS**: the system asks **once**. The first "Don't Allow" is already final:
`Permission.camera.request()` returns `permanentlyDenied` the next time (iOS
never shows the dialog twice) → my dialog → Settings.
The fourth Photos state is **`limited`** ("Selected Photos", iOS 14+), next to
granted / denied / restricted. (`image_picker`'s gallery uses the system
picker, so it needs no permission at all.)

iOS setup: `NSCameraUsageDescription` and `NSPhotoLibraryUsageDescription` in
`Info.plist`. This project builds with Swift Package Manager, where
`permission_handler_apple` enables `PERMISSION_CAMERA` by itself when it finds
`NSCameraUsageDescription` in `Info.plist` (with CocoaPods it would be
`'PERMISSION_CAMERA=1'` in the Podfile's `GCC_PREPROCESSOR_DEFINITIONS`).

The avatar is copied to `Documents/avatar.jpg`; prefs store only the **name**
`avatar.jpg` — on iOS the container path changes between installs/updates, so
the full path is rebuilt at startup.

### Links

`mailto:` → `Uri(scheme: 'mailto', path: email)`, `tel:` →
`Uri(scheme: 'tel', path: phoneDigits)`, website → `Uri.parse('https://$website')`,
all through `launchUrl`; `false` → SnackBar "No app can open this".
Android 11+: `<queries>` for `VIEW https`, `SENDTO mailto`, `DIAL tel`.

Breaking it: `launchUrl(Uri.parse('kbtu.edu.kz'))` — no scheme, so it is a
relative path, not a web address → `false`, nothing opens. With `https://` the
browser opens.

## Build note

`permission_handler_android` 14.x compiles against API 37. The SDK manager
installs that platform as `android-37.0`, while `compileSdk = 37` asks for
`android-37`, so `android/app/build.gradle.kts` uses
`compileSdk { version = release(37) { minorApiLevel = 0 } }` and
`android/build.gradle.kts` maps plugins asking for 37 to the same platform.

## Checks

- `flutter analyze` → No issues found!
- `dart format .` → 0 changed
- `flutter test` → 14 tests passed (header with/without token, fake login/logout,
  cache round trip, offline fallback + rethrow, cache does not hide 5xx)
- `grep -rln "package:http" lib/` → `lib/main.dart`, `lib/core/api/api_client.dart`
- `unawaited_futures: true` in `analysis_options.yaml`
