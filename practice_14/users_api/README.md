# users_api — Practice 14: Ship It

The users app from Practices 11–13, made shippable: its own id
(`kz.daryn.users`), a version from pubspec, a release signed with my upload
key, one codebase for local / staging / prod / fakes, an About screen that
says which build you are holding. Details for each level: [NOTES.md](NOTES.md).

## Run and build

| | command |
|---|---|
| defaults (local, public host) | `flutter run` |
| no network at all: two fake users | `flutter run --dart-define=USE_FAKES=true` |
| local environment from file | `flutter run --dart-define-from-file=env/local.json` |
| production release APK | `flutter build apk --release --dart-define-from-file=env/prod.json` |

Any value can also be set by hand, e.g.
`flutter run --dart-define=ENV=staging --dart-define=API_HOST=example.invalid`.

Variables (read only in `lib/core/env.dart`):

| name | default | meaning |
|---|---|---|
| `API_HOST` | `jsonplaceholder.typicode.com` | the API server |
| `ENV` | `local` | shown in About: local / staging / prod |
| `USE_FAKES` | `false` | `true` → `FakeUserRepository`, no network |

## Download

Latest release: **v1.0.1 (1.0.1+2)**, see the GitHub Release
"Users 1.0.1+2". *Try it on your phone:* download
`app-arm64-v8a-release.apk`, open it, allow "install unknown apps".

## Pre-release checklist

Each box has its proof: a command, a file or a screenshot.

- [x] **applicationId** is reverse-domain and mine: `kz.daryn.users` (`android/app/build.gradle.kts`)
- [x] **Version** bumped and read from pubspec: `1.0.1+2`; Gradle uses `flutter.versionCode` / `flutter.versionName` (`aapt dump badging`)
- [x] **Signed with my upload key**, not debug: `apksigner verify --print-certs` → `CN=Daryn Nursadyk` (NOTES, Level 2)
- [x] **No secret committed**: `.gitignore` has `*.jks`, `*.keystore`, `android/key.properties`; `git log --all --diff-filter=A --name-only | grep -e jks -e key.properties` → nothing
- [x] **Key backed up** off this laptop: iCloud Drive (NOTES, Level 2)
- [x] **Environment baked in**: `--dart-define-from-file=env/prod.json`; `grep -rn fromEnvironment lib/` → only `env.dart`
- [x] **No debug-only UI in release**: developer host tile behind `kDebugMode` (release Settings screenshot)
- [x] **INTERNET** declared in `src/main/AndroidManifest.xml` (NOTES, Level 4)
- [x] **Name and icon**: "Users", adaptive icon (`flutter_launcher_icons`)
- [x] **Splash**, Android 12 included (`flutter_native_splash`, emulator Android 16)
- [x] **Obfuscated** with `--obfuscate --split-debug-info`; **symbols archived** in `releases/1.0.1+2/symbols/`
- [x] **Quality**: `flutter analyze` → 0 issues, `dart format .` → 0 changed, `flutter test` → all passed, `tool/check_layers.sh` → empty
- [x] **Real phone**: installed from the file over mobile data; first launch, airplane mode, denied camera, rotation, About (`screenshot_about_release.png`)
- [x] **GitHub Release** v1.0.1 with the arm64 APK, sha256 matches the local file (`screenshot_release_page.png`)

## Signing

A release build needs `android/key.properties` (gitignored), pointing to the
upload key outside the repo:

```
storePassword=…
keyPassword=…
keyAlias=upload
storeFile=/absolute/path/upload-keystore.jks
```

## Checks

```
flutter analyze
dart format .
flutter test
tool/check_layers.sh       # prints nothing
```
