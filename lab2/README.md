# Shelfie: a reading tracker (Lab 2)

A Flutter client for two REST APIs. The **catalogue** comes from Open Library (public, read-only):
search by title/author within a subject, with nested work details. The **shelf** is the user's own
collection with full CRUD on a MockAPI.io backend: status, pages read, rating, review, start date.
Sign-in uses dummyjson.com, which issues a real JWT. The app works offline (cached catalogue) and
fully without network via `USE_FAKES=true`.

| Catalogue | My shelf | Item form |
|---|---|---|
| ![catalogue](docs/screenshot_catalogue.png) | ![shelf](docs/screenshot_shelf.png) | ![form](docs/screenshot_form.png) |

## Run

```bash
# defence / no network: every repository is a Fake…   (sign in: emilys / emilyspass)
flutter run --dart-define=USE_FAKES=true --dart-define=ENV=fakes

# real APIs (the MockAPI host is set in env/dev.json → SHELF_HOST)
flutter run --dart-define-from-file=env/dev.json

# tests, lints, format, layers
flutter test
flutter analyze
dart format .
tool/check_layers.sh            # prints nothing when the layers are clean

# release (R43)
flutter build apk --release --split-per-abi --obfuscate \
  --split-debug-info=symbols/1.0.0+1 --dart-define-from-file=env/prod.json
```

**MockAPI setup:** create a project at mockapi.io and a resource `shelf` with the fields
`bookId` (string), `title` (string), `author` (string), `coverId` (number), `status` (string),
`pagesRead` (number), `totalPages` (number), `rating` (number), `review` (string),
`startedOn` (string). Put `<id>.mockapi.io` into `env/*.json` → `SHELF_HOST`.

## API responses (Postman)

Shelf base URL (`{{shelf}}` in the screenshots): `https://6b1db10b7933f61bef1bbc85.mockapi.io/api/v1/shelf`.
To repeat the requests, import [docs/shelfie.postman_collection.json](docs/shelfie.postman_collection.json) and send them in order:
request 3 creates a book and stores its id for requests 5–7.

| Request | Status | Screenshot |
|---|---|---|
| Open Library: `GET /search.json` | 200 | [search](docs/postman_catalogue_search.png) |
| Open Library: `GET /works/{id}.json` | 200 | [detail](docs/postman_catalogue_detail.png) |
| MockAPI: `POST /shelf` | 201 | [create](docs/postman_shelf_create.png) |
| MockAPI: `GET /shelf` | 200 | [list](docs/postman_shelf_list.png) |
| MockAPI: `PUT /shelf/{id}` | 200 | [update](docs/postman_shelf_update.png) |
| MockAPI: `DELETE /shelf/{id}` | 200 | [delete](docs/postman_shelf_delete.png) |
| MockAPI: `DELETE` of a deleted id | 404 | [not found](docs/postman_shelf_404.png) |

## Architecture in five lines

1. `lib/core/api/ApiClient` is the only class that touches the wire: `Uri.https`, a 10 s timeout, status → sealed `ApiException`, JSON decode, the Bearer header from `SecureStore`.
2. One repository per resource behind an `abstract interface class`, with an `Http…` and a `Fake…` (deterministic, `failWith`). `main.dart` is the only file that picks one.
3. Models are immutable (`final`, `const`, `copyWith`). `fromJson` uses typed `req<T>/opt<T>` reads, so a wrong type names the field. Derived values (progress, pages left, author) are getters.
4. One `ChangeNotifier` per feature (`CatalogueModel`, `ShelfModel`, `AuthModel`, `SettingsModel`, `ProfileModel`), with no `BuildContext`. Screens `watch` in build, `read` in callbacks, `select` for the badge.
5. Every list goes through `ListStateView` (loading · error with Retry · empty · data). Settings, token and photo are read before `runApp`.

```
lib/
  main.dart                 composition root (USE_FAKES switch)
  core/  api/ app/ links/ storage/ widgets/ env.dart
  features/  catalogue/  shelf/  account/
test/  mirrors lib/
```

## Tests

**56 tests, all green, offline, about 3 s** (`flutter test`): `fromJson` valid / wrong type / round-trip
for every model; MockClient mappings for 401, 400, 404, 500, SocketException, a timeout (fake_async),
bad JSON; repository method/Content-Type/status expectations; offline cache with `savedAt`; debounce and
late-answer handling; the shelf rules (one request per double tap, no duplicates, delete follows the
server, sorting does not mutate); widget tests for the error state + Retry of both lists, the grid at
600 px, delete-asks-first, and an end-to-end catalogue → detail → form → save.

```
$ flutter analyze
No issues found!
$ dart format .
Formatted 79 files (0 changed)
```

## Team

Individual work. See [TEAM.md](TEAM.md) for the areas, the workflow and the backend.

| Area | Owner |
|---|---|
| core, catalogue, shelf, account, tests, release | Daryn Nursadyk |

## Decisions

1. REST Countries v3 was shut down and v5 needs a key, so the catalogue is Open Library, whose works have real nested objects (`description` as String or `{type, value}`, `links[]`). (Daryn)
2. The search runs on the server with `q` + `subject` + `limit=30`. Typing is debounced 400 ms and queries shorter than 3 letters are not sent (Open Library answers 422). (Daryn)
3. One `ApiClient` class and three instances: only the shelf's gets the `SecureStore`, so the token never travels to Open Library. (Daryn)
4. `json.req<T>()` instead of bare `as`, so a broken server answer becomes `BadResponseException("shelf: field "pagesRead": expected num, got String")`, not a red screen. (Daryn)
5. The catalogue cache lives in Documents, keyed by subject + query, with `savedAt`. It is shown only for the same search and only when there is no connection, with a "saved 2 h ago" banner. (Daryn)
6. Only the newest catalogue request may update the screen. An older answer that arrives late is ignored (request counter). (Daryn)
7. The shelf list changes only after the server answers (201 / 200 / 204), never optimistically. (Daryn)
8. "A book cannot be added twice" is checked in `ShelfModel.save` before any request, and the detail screen shows "On your shelf". (Daryn)
9. The token goes to flutter_secure_storage. Dark mode, default subject and the avatar *file name* go to shared_preferences. Nothing user-visible goes to the Temporary directory. (Daryn)
10. The camera permission is asked at the tap, and `permanentlyDenied` leads to our dialog and then `openAppSettings()`. (Daryn)
11. Routes are typed with their result (`MaterialPageRoute<ShelfEntry>`), a bug the emulator found (see `docs/trace.md`). (Daryn)

## Pre-release checklist (14 boxes)

- [x] `flutter analyze`: 0 issues. Proof: the output above.
- [x] `dart format .`: no diff. Proof: the output above.
- [x] `flutter test`: 56 green, offline. Proof: `flutter test`.
- [x] `tool/check_layers.sh` prints nothing. Proof: run it.
- [x] applicationId `kz.nursadyk.reading_tracker`; minSdk/versionCode/versionName from `flutter.*`. Proof: `android/app/build.gradle.kts`.
- [ ] Version bumped to `1.0.1+2`. Proof: `pubspec.yaml`, About screen.
- [x] Own keystore; `key.properties` and `*.jks` gitignored. Proof: `git check-ignore -v android/key.properties android/app/upload-keystore.jks`.
- [x] Release signed with it. Proof: `docs/keytool-printcert.txt`.
- [x] Built with `--release --split-per-abi --obfuscate --split-debug-info`. Proof: `symbols/1.0.0+1/`.
- [x] `env/prod.json`; `fromEnvironment` only in `lib/core/env.dart`. Proof: `tool/check_layers.sh`.
- [x] Own adaptive icon, Android 12 splash, app name "Shelfie". Proof: `assets/icon/`, `res/values-v31/styles.xml`.
- [x] Only INTERNET + CAMERA; iOS `NSCameraUsageDescription`. Proof: the manifest and `Info.plist`.
- [x] Installed from the APK file on a real phone over mobile data. Proof: [docs/phone_check.mp4](docs/phone_check.mp4) (private parts cut out): 4G, add a book, camera permission and photo, restart still signed in, airplane mode with the saved list.
- [ ] Two GitHub Releases (v1.0.0, v1.0.1) with the arm64 APK. Proof: _links_.
