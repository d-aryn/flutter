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

## Level 2 — a key you never commit

`.gitignore` got `*.jks`, `*.keystore`, `android/key.properties`,
`env/*.local.json` and was committed **before** the key existed.

The upload key lives outside the project: `~/upload-keystore.jks`
(PKCS12, alias `upload`, RSA 2048, valid 10000 days).
Backup: a copy of `upload-keystore.jks` in iCloud Drive (off this laptop). The password is kept separately, never next to the file and never in this repo.

**The release is signed with my key.**

```
$ flutter build apk --release
✓ Built build/app/outputs/flutter-apk/app-release.apk (53.7MB)

$ keytool -printcert -jarfile build/app/outputs/flutter-apk/app-release.apk
Not a signed jar file
```

`keytool -printcert -jarfile` reads only the old v1 (JAR) signature. With
`minSdk` 24 the Android Gradle Plugin signs with APK Signature Scheme v2 only,
so keytool finds nothing. `apksigner` from the SDK build-tools reads v2:

```
$ apksigner verify --verbose --print-certs build/app/outputs/flutter-apk/app-release.apk
Verifies
Verified using v1 scheme (JAR signing): false
Verified using v2 scheme (APK Signature Scheme v2): true
Number of signers: 1
Signer #1 certificate DN: CN=Daryn Nursadyk, OU=Student, O=KBTU, L=Almaty, ST=Almaty, C=KZ
Signer #1 certificate SHA-256 digest: 87b74688243c1da0630daa0ea947b6b670aa0a45eafe064060a9b62eb910a455
```

The debug APK, for contrast: `Signer #1 certificate DN: C=US, O=Android, CN=Android Debug`.

`git status --ignored` shows `!! android/key.properties` (ignored); the key
is not in the project at all. `git log --all --diff-filter=A --name-only | grep -e jks -e key.properties`
prints nothing.

`android/key.properties` (gitignored) holds `storePassword`, `keyPassword`,
`keyAlias=upload` and the absolute `storeFile`. `build.gradle.kts` loads it
into `keystoreProperties`, creates `signingConfigs.release`, and
`buildTypes.release` uses `signingConfigs.getByName("release")` with
`isMinifyEnabled = true`. The Flutter template had `getByName("debug")`
there: a release signed with the debug key, which Play refuses.

**If I had committed the key and the passwords** a classmate could build an
APK with *my* `applicationId` (`kz.daryn.users`), sign it with *my* key and
publish it as an update: every phone that has my app would accept it as
mine, because Android trusts "same id + same signature" and nothing else.
Malware delivered as an update, under my name.

**Play App Signing** splits the key in two. The key that signs what users
install (the *app signing key*) stays with Google; my key is only the
*upload key*, used to prove an upload is from me. If the upload key leaks or
is lost, Google can reset it (support request) and I keep updating the same
app. Without Play App Signing a lost or leaked key means a new app with a new
id.

**Scrubbing a file from git history** (rewrites every commit, then a force push;
the key must be treated as leaked anyway and replaced):

```
git filter-repo --invert-paths --path android/key.properties --path upload-keystore.jks
git push --force --all
```

(Older equivalent: `git filter-branch --index-filter "git rm --cached --ignore-unmatch android/key.properties" -- --all`.)

## Level 3 — one codebase, three environments

`lib/core/env.dart` is the only file that knows the variable names:

```
$ grep -rn fromEnvironment lib/
lib/core/env.dart:5:  static const host = String.fromEnvironment(
lib/core/env.dart:9:  static const useFakes = bool.fromEnvironment('USE_FAKES');
lib/core/env.dart:10:  static const name = String.fromEnvironment('ENV', defaultValue: 'local');
```

`main.dart` (the composition root) picks the repository with
`Env.useFakes ? FakeUserRepository() : HttpUserRepository(api, UsersCache())`
and builds `ApiClient(store, host: devHost ?? Env.host)`. No `if (isProd)`
anywhere. `env/local.json` and `env/prod.json` hold `API_HOST` + `ENV`; nothing
secret, so they are committed.

**Checked on the emulator (Android 16):**

| build | list | About |
|---|---|---|
| `--dart-define=USE_FAKES=true`, airplane mode on | two users, instantly | `debug · local · jsonplaceholder.typicode.com`, "Data: fakes (USE_FAKES) — no network" |
| `--dart-define=ENV=staging --dart-define=API_HOST=example.invalid` (data cleared, so no cache) | Offline view, "No connection" + Retry | `staging · example.invalid` |
| `flutter build apk --release --dart-define-from-file=env/prod.json` | ten users over the network | `1.0.1 (2) · release · prod · jsonplaceholder.typicode.com`; no developer tile in Settings |

**Break it on purpose — a release without the env file.** Here the default
host (`defaultValue` in `env.dart`) is the public one, so a release built
without `--dart-define-from-file` still works; About just says `local`
instead of `prod`. That one word is the warning. Had the default been the
laptop's `10.0.2.2:8080`, the phone would get an empty list: `10.0.2.2` means
"my host machine" only inside the Android emulator, and on a real phone it
leads nowhere. About shows `API host: 10.0.2.2:8080`, and that one line is
the whole diagnosis (lecture, question 6).

**The developer host switch.** Settings → "Developer: API host" (only
`if (kDebugMode)`) lets a tester pick a host. The choice goes to
shared_preferences (`devApiHost`); `main()` reads it before building the
`ApiClient`, so it applies after a restart.

*Why not `fromEnvironment`:* `String.fromEnvironment` is a **compile-time
constant**. Its value is baked into the binary when `flutter build` runs and
can never change on the device. A runtime choice needs a runtime store, so:
shared_preferences.

*Why never in release:* a hidden switch in a shipped app lets anyone point it
at their own server, which then receives every request with the user's
`Authorization` token. It is also a way to run the app against staging data
by accident. `kDebugMode` is a `const`, so in a release build
`if (kDebugMode) …` is `if (false) …`: the compiler removes the tile and the
`DevHostTile` class from the binary entirely, and `main()` never reads the
saved host. Confirmed: the release Settings screen has no developer tile.

## Level 4 — an icon, a splash and a name

**Icon.** My own: two people (white in front, indigo-100 behind) on indigo
`#3949AB`, the app's seed colour. Drawn by a small script into
`assets/icon/icon.png` (1024², **no alpha**, iOS rejects alpha in app icons)
and `assets/icon/icon_foreground.png` (1024², transparent, the glyph inside
the adaptive icon's safe zone). `dart run flutter_launcher_icons` generated the
Android mipmaps + `mipmap-anydpi-v26/ic_launcher.xml` (adaptive: background
colour + foreground layer) and the iOS `AppIcon.appiconset`.

**Splash.** `assets/splash/splash.png` (pre-12 Android + iOS) and
`assets/splash/android12.png` (1152², glyph inside the central 768 circle),
colour `#3949AB`. `dart run flutter_native_splash:create` rewrote
`launch_background.xml`, `values/styles.xml`, `values-night/styles.xml`
(the `windowSplashScreen*` attributes Android 12+ reads), the iOS
`LaunchScreen.storyboard` and `LaunchImage`. All generated files committed.

**Name.** `android:label="Users"` (AndroidManifest), `CFBundleDisplayName`
`Users` (Info.plist), `MaterialApp(title: 'Users')`.

**Checked on the emulator (Android 16, so the Android 12 splash API):** the
app drawer shows my round icon labelled "Users"; a cold start shows my glyph
on indigo, then the app, with no white screen and no Flutter logo.

**Break it on purpose — no INTERNET in the main manifest.** The debug
manifest (`src/debug/AndroidManifest.xml`) declares INTERNET so `flutter run`
always works; the release build merges only `src/main`. With the line removed:

```
$ adb shell dumpsys package kz.daryn.users | grep INTERNET
(nothing: not requested)
```

The release APK, Wi-Fi on: "No connection" **instantly**, on every Retry.
The OS refuses the socket before any request leaves the phone. Put back:
`android.permission.INTERNET: granted=true`, and Retry now shows the spinner
and really goes to the network. (At that moment jsonplaceholder itself was
not answering, even `curl` from the Mac timed out, so the request ended in the
10 s timeout. That is a different failure: slow, not instant.) This is
suspect number two of the lecture's question 6: works in debug, offline in
release.

## Level 5 — the release

```
$ flutter build apk --release --split-per-abi --obfuscate \
    --split-debug-info=build/symbols --dart-define-from-file=env/prod.json
✓ Built build/app/outputs/flutter-apk/app-armeabi-v7a-release.apk (15.3MB)
✓ Built build/app/outputs/flutter-apk/app-arm64-v8a-release.apk (18.1MB)
✓ Built build/app/outputs/flutter-apk/app-x86_64-release.apk (19.6MB)
```

| build | size |
|---|---|
| `flutter build apk --debug` | 185.5 MB (JIT, the Dart kernel, all ABIs, debug symbols) |
| `flutter build apk --release` (one APK, all ABIs) | 53.8 MB |
| **`app-arm64-v8a-release.apk`** (obfuscated, one ABI) | **18.1 MB**, about 10× smaller than debug |

**versionCode per ABI.** With `--split-per-abi` Flutter sets
`versionCode = 1000 × abi + build number` so that every ABI's APK has its own
code on the store: `armeabi-v7a` → 1002, `arm64-v8a` → 2002, `x86_64` → 4002
(`aapt dump badging`). So About on the arm64 APK says `1.0.1 (2002)`; the
build number `+2` is the last digits. The universal APK and the `.aab` keep
`versionCode 2`.

**Archive.** `releases/1.0.1+2/` holds `app-arm64-v8a-release.apk` and
`symbols/` (`app.android-arm64.symbols`, `-arm`, `-x64`). The folder is
gitignored: the APK goes to the GitHub Release, and the symbols belong to
*this* build only (another build, even from the same commit, gets different
obfuscated names and needs its own symbols).

**A crash without symbols.** An obfuscated release prints no file names, no
line numbers and no function names, only addresses into the AOT snapshot:

```
*** *** *** *** *** *** *** *** *** *** *** *** *** *** *** ***
pid: 8123, tid: 8150, name 1.ui  >>> kz.daryn.users <<<
os: android arch: arm64 comp: yes sim: no
build_id: '6b3c…'
isolate_dso_base: 7b2c400000, vm_dso_base: 7b2c400000
isolate_instructions: 7b2c4d2000, vm_instructions: 7b2c4c0000
    #00 abs 0000007b2c5f9a1c virt 00000000001f9a1c _kDartIsolateSnapshotInstructions+0x127a1c
    #01 abs 0000007b2c5f8e40 virt 00000000001f8e40 _kDartIsolateSnapshotInstructions+0x126e40
```

and type names are scrambled too (`Instance of 'aX'`). Turning it back into
`file.dart:line` needs exactly the symbols file of that build:

```
flutter symbolize -i crash.txt -d releases/1.0.1+2/symbols/app.android-arm64.symbols
```

**The .aab.** `flutter build appbundle --release --dart-define-from-file=env/prod.json`
→ `build/app/outputs/bundle/release/app-release.aab` (52.7 MB). It is what
Play wants (Play cuts per-device APKs from it and signs them with the app
signing key). It cannot be installed directly:

```
$ adb install build/app/outputs/bundle/release/app-release.aab
adb: filename doesn't end .apk or .apex
```

**The archived arm64 APK on the emulator:** icon and name "Users", my
splash, About = `Users · Version 1.0.1 (2002) · release · prod ·
jsonplaceholder.typicode.com`, no developer tile in Settings. Signed with my
key (`apksigner`: `CN=Daryn Nursadyk, OU=Student, O=KBTU`).
