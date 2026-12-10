# Practice 14 — Ship It · NOTES

A release is a release when all fourteen boxes are ticked, not when the build
command succeeds.

## Level 1 — identity and version

`applicationId = "kz.daryn.users"`, `namespace` the same (`MainActivity.kt`
moved to `kotlin/kz/daryn/users/`). `minSdk`, `targetSdk`, `versionCode`,
`versionName` all come from `flutter.*` — nothing is typed in Gradle.

**`version: 1.0.0+1` — two halves, two readers.**

| half | Android | iOS | who reads it | when it changes |
|---|---|---|---|---|
| `1.0.0` (build name) | `versionName` | `CFBundleShortVersionString` | **people** — the store page, the About screen, a bug report ("it crashes on 1.0.0") | when *you* decide the release is different: major.minor.patch |
| `+1` (build number) | `versionCode` | `CFBundleVersion` | **the store and the OS** — an integer compared to decide "is this newer?" | **on every upload**, strictly increasing, even if `1.0.0` stays the same |

The store does not care about `1.0.0` at all; it rejects an upload whose
build number is not greater than the last one. The OS refuses to install an
APK over a newer `versionCode` (downgrade).

**About screen.** Settings → About shows `Version 1.0.0 (1)`, `debug`,
`local`, `jsonplaceholder.typicode.com`, and opens `showLicensePage`.
`pubspec.yaml` → `1.0.1+2`, restart → `Version 1.0.1 (2)`: one file edited.

On Android the version lives in the APK's manifest, not in Dart: a hot
restart does not change it, a rebuild (stop → `flutter run`) does.

**Break it on purpose** (emulator, Android 16). `versionCode = 1` hard-coded
in `android/app/build.gradle.kts`, pubspec bumped to `1.0.1+3`, rebuilt. The
emulator already had build 2, and Android itself refused the update:

```
$ adb install -r build/app/outputs/flutter-apk/app-debug.apk
Failure [INSTALL_FAILED_VERSION_DOWNGRADE: Downgrade detected:
Update version code 1 is older than current 2]
```

After an uninstall it installed, and About says `Version 1.0.1 (1)`. The
`+3` was ignored, because Gradle no longer reads pubspec. Play would reject
this upload the same way: version code 1 has already been used. That is the
third-upload rejection from the lecture. `flutter.versionCode` put back,
pubspec back to `1.0.1+2`, About → `1.0.1 (2)`.
