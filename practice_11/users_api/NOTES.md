# Practice 11 — A Real Server · NOTES

API: `https://jsonplaceholder.typicode.com`

## Level 1 — what came over the wire

| Request | Status | Content-Type | Body |
|---|---|---|---|
| `GET /users` | 200 | `application/json; charset=utf-8` | a **list** of **10** user objects |
| `GET /users/1` | 200 | `application/json; charset=utf-8` | one user object |
| `GET /users/999` | **404** | `application/json; charset=utf-8` | `{}` — an empty object, not an error message |
| `POST /users` (body JSON, `Content-Type: application/json`) | **201 Created** | `application/json; charset=utf-8` | everything I sent echoed back **plus `"id": 11`** (nothing is really saved) |
| `GET /users?id=3` | 200 | `application/json; charset=utf-8` | a **list of one** `[ {...} ]`, not an object |

Nested objects: `address`, `company`. Nested twice: `address.geo`.
In the real data no field is ever missing or null; `website` is the one I treat
as optional (`String?`). `lat` / `lng` are **strings** on the wire (`"-37.3159"`)
and become `double` via `double.parse`.

### User (top level)

| field | JSON type | Dart type | nullable? |
|---|---|---|---|
| id | number (int) | `int` | no |
| name | string | `String` | no |
| username | string | `String` | no |
| email | string | `String` | no |
| address | object | `Address` | no |
| phone | string (`"1-770-736-8031 x56442"`) | `String` (+ `phoneDigits`) | no |
| website | string | `String?` | **yes (my choice)** |
| company | object | `({String name, String catchPhrase})` | no |

### address

| field | JSON type | Dart type | nullable? |
|---|---|---|---|
| street | string | `String` | no |
| suite | string | `String` | no |
| city | string | `String` | no |
| zipcode | string (`"92998-3874"`) | `String` | no |
| geo | object | `Geo` | no |

### address.geo

| field | JSON type | Dart type | nullable? |
|---|---|---|---|
| lat | **string** | `double` (`double.parse`) | no |
| lng | **string** | `double` (`double.parse`) | no |

### company

| field | JSON type | Dart type | nullable? |
|---|---|---|---|
| name | string | `String` | no |
| catchPhrase | string | `String` | no |
| bs | string | — (not stored) | no |

## Status → exception (Level 3)

| status / failure | exception |
|---|---|
| `SocketException`, `ClientException`, timeout 10 s | `NoConnectionException` |
| 401 | `UnauthorizedException` |
| 404 (`/users/999`) | `NotFoundException` |
| ≥ 500 | `ServerException(status)` |
| bad JSON / a cast that fails in `fromJson` / POST not 201 | `BadResponseException(detail)` |

Breaking it on purpose:
- `json['lat'] as double` → `type 'String' is not a subtype of type 'double' in type cast`.
- `"id": "1"` → same kind of error on `id` → repository turns it into `BadResponseException`.
- Removing the 404 line from `_check`: `/users/999` decodes `{}`, then `fromJson`
  fails on `id` → `BadResponseException` — the right type of error, the wrong cause.
  That's why status is checked before the body.

## `grep -rn "package:http" lib/`

```
lib/core/api/api_client.dart
lib/features/users/user_repository.dart
lib/main.dart      ← composition root: the one place that says http.Client()
```

## Level 5 — two kinds of "no network"

| test | what happens | time to Offline view |
|---|---|---|
| Airplane mode, pull to refresh | `SocketException` immediately | ___ s (expected < 1 s) |
| Hotspot with no internet, pull to refresh | packets leave, nothing returns → `TimeoutException` | ___ s (expected ≈ 10 s) |

DevTools → Network: `screenshot_timeout.png` (no status, ~10 000 ms),
`screenshot_200.png` (200 with the body). One tap on Save → one POST, 201.
