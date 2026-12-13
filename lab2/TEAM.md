# TEAM

> Individual Lab 2: one author, no partner.

| Name | GitHub |
|---|---|
| Daryn Nursadyk | @d-aryn |

**Backend:** catalogue — Open Library (`https://openlibrary.org`, public, read-only);
shelf — MockAPI.io, resource `shelf`, base URL `https://6b1db10b7933f61bef1bbc85.mockapi.io/api/v1/shelf`
(set in `env/prod.json` → `SHELF_HOST`, `SHELF_PATH`); sign-in — dummyjson.com `/auth/login`.

**Split:** none, every area has the same owner.

## Owners

| Area | Owner |
|---|---|
| `lib/core/api/` (ApiClient, ApiException, json_read, json_parse) | Daryn Nursadyk |
| `lib/core/storage/`, `lib/core/env.dart` | Daryn Nursadyk |
| `lib/core/widgets/`, `lib/core/links/`, `lib/core/app/` | Daryn Nursadyk |
| `lib/features/catalogue/` (model, repositories, cache, CatalogueModel, screens) | Daryn Nursadyk |
| `lib/features/shelf/` (model, repositories, ShelfModel, list, form) | Daryn Nursadyk |
| `lib/features/account/` (auth, settings, profile photo, About) | Daryn Nursadyk |
| `test/core/**`, `test/features/catalogue/**` | Daryn Nursadyk |
| `test/features/shelf/**`, `test/features/account/**` | Daryn Nursadyk |
| Release (signing, icon, splash, env, GitHub Releases) | Daryn Nursadyk |

## Workflow

- Branches: `feature/<name>` (e.g. `feature/shelf-form`, `feature/offline-cache`).
- Changes reach `main` through pull requests. There is no second person to review them, so the author
  checks the diff and merges.
- Commit messages name the change (`add offline cache for catalogue`), never `fix`, `wip`, `final`.
- Before a PR: `flutter analyze`, `dart format .`, `flutter test`, `tool/check_layers.sh` — all clean.

## Contributions

```
# paste `git shortlog -sn` here on the day of the defence
```

## Decisions

1. Open Library as the catalogue: REST Countries v3 was shut down and v5 needs an API key.
2. The search runs on the server (`q` + `subject`, `limit=30`), never a filter over everything.
3. One `ApiClient` class, three instances; only the shelf instance gets the `SecureStore`, so the token never leaves for Open Library.
4. `json.req<T>() / opt<T>()` reads instead of bare `as` — a wrong type names the field in `BadResponseException`.
5. The catalogue cache is keyed by subject + query and stores `savedAt`; a cache for another search is not shown.
6. The shelf list is never sorted in place: `visible` returns a sorted, filtered copy.
7. Save/delete follow the server: the list changes only after 201 / 200 / 204.
8. "A book cannot be added twice" is checked in `ShelfModel.save`, before any request.
9. Token in flutter_secure_storage; dark mode, subject and the avatar FILE NAME in shared_preferences.
10. `USE_FAKES` is decided only in `main.dart`; fakes are deterministic and fail on demand (`failWith`).
