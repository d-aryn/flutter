# Packages — one verdict each (R33)

Data from pub.dev on 2026-11-26 for the version locked in `pubspec.lock`
(points = pub points out of 160; deps = direct dependencies of the package).

| Package | Version · released | Publisher | Platforms | Points | Deps | Verdict |
|---|---|---|---|---|---|---|
| http | 1.6.0 · 2025-11-10 | dart.dev | all six | 160 | 4 | The Dart team's client with `MockClient` for tests — the only thing ApiClient needs. |
| provider | 6.1.5+1 · 2025-08-19 | dash-overflow.net | all six | 150 | 3 | The course's DI + `watch / read / select`; small, stable, recommended by the Flutter docs. |
| shared_preferences | 2.5.6 · 2026-10-05 | flutter.dev | all six | 160 | 7 | First-party key–value store for non-secret settings (dark mode, subject, avatar file name). |
| flutter_secure_storage | 11.2.0 · 2026-09-16 | steenbakker.dev | all six | 160 | 7 | Keychain / Keystore for the token — the only acceptable place for a secret. |
| path_provider | 2.1.6 · 2026-06-15 | flutter.dev | android, ios, desktop | 160 | 6 | First-party; gives Documents for the catalogue cache and the profile photo. |
| image_picker | 1.2.4 · 2026-10-06 | flutter.dev | all six | 160 | 8 | First-party camera access for the profile photo; Cancel returns null. |
| permission_handler | 13.0.2 · 2026-09-04 | baseflow.com | android, ios, windows, web | 160 | 7 | Gives every permission status incl. `permanentlyDenied` + `openAppSettings()`; needs compileSdk 37. |
| url_launcher | 6.3.3 · 2026-10-02 | flutter.dev | all six | 160 | 8 | First-party; opens https: and mailto: links and returns a bool we check. |
| package_info_plus | 10.2.2 · 2026-10-01 | fluttercommunity.dev | all six | 150 | 10 | Version + build number for the About screen, read from the binary, not hard-coded. |
| flutter_lints (dev) | 6.0.0 · 2025-05-27 | flutter.dev | all six | 160 | 1 | The recommended lint set; extended in `analysis_options.yaml`. |
| fake_async (dev) | 1.3.3 · 2025-01-28 | dart.dev | all six | 150 | 2 | Lets tests jump over the 10 s timeout and the 400 ms debounce instantly. |
| shared_preferences_platform_interface (dev) | 2.4.2 · 2026-03-25 | flutter.dev | all six | 150 | 2 | Only for `InMemorySharedPreferencesAsync` in widget tests, so settings run without a platform channel. |
| flutter_launcher_icons (dev) | 0.14.4 · 2025-06-10 | fluttercommunity.dev | android, ios, desktop | 150 | 7 | Generates the adaptive Android icon and iOS icons from one PNG; build-time only. |
| flutter_native_splash (dev) | 2.4.8 · 2026-05-29 | jonhanson.net | android, ios, web | 150 | 11 | Generates the Android 12 splash and the iOS launch screen; build-time only, not in the APK. |

`pubspec.lock` is committed: everyone (and the defence machine) builds with exactly these versions.
