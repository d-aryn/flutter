# Changelog

All notable changes. Each version matches a GitHub Release with the arm64 APK attached.

## [1.0.0+1] — 2026-12-13

### Added
- Catalogue from Open Library: search via `q` + `subject`, debounced; list → grid at 600 px.
- Book detail with nested description/links, url_launcher (https:, mailto:).
- Shelf with full CRUD on MockAPI; form with validators, date picker, PopScope.
- Sign-in with dummyjson (JWT in flutter_secure_storage).
- Settings (dark mode, default subject) and a camera profile photo.
- About screen: version, build mode, environment, host, licences.
- Offline cache of the last catalogue page in Documents.
- `--dart-define=USE_FAKES=true` runs the whole app without network.
- Stale banner says how old the cache is ("saved 2 h ago"); the timestamp is stored with the file.
- Status filter (ChoiceChips) on the shelf.

### Fixed before the release
- "Add to my shelf" crashed: routes are now typed with their result (`MaterialPageRoute<ShelfEntry>`).
- The first loads after sign-in notified listeners during build (gray body in release); moved to a post-frame callback.
- The connection error no longer claims "You are offline": it also covers a server that does not answer within 10 s.
