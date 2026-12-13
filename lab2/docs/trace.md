# Stack traces, annotated (R38)

How to read one: **message** → the **first frame that is our own code** (`package:reading_tracker/…`,
with line:column) → the **path** of calls that led there. Frames from `package:flutter/…` and
`dart:…` are the framework; skip them until the first own frame.

## 1. A planted crash: a wrong type in the server's JSON

Planted: the shelf server sends `"pagesRead": "151"` (a String) instead of a number.
Run without the repository around it (as a bare `fromJson` call in a test):

```
FormatException: field "pagesRead": expected num, got String
package:reading_tracker/core/api/json_read.dart 10:5           JsonRead.req
package:reading_tracker/features/shelf/shelf_entry.dart 44:21  new ShelfEntry.fromJson
test/zz_trace_tmp_test.dart 6:16                               main.<fn>
```

| | |
|---|---|
| **Message** | `FormatException: field "pagesRead": expected num, got String`: says *which field* and *what type*, because the typed reader writes it that way. |
| **First own frame** | `json_read.dart 10:5` `JsonRead.req`: line 10, column 5 is the `throw FormatException(...)`. That's where it was **detected**, not the cause. |
| **Frame that matters** | `shelf_entry.dart 44:21` `new ShelfEntry.fromJson`: column 21 is `json.req<num>('pagesRead')`. The cause is the server data, not our code. |
| **Path** | test → `ShelfEntry.fromJson` → `JsonRead.req` → throw. |
| **In the app** | The same call runs inside `parseJson('shelf', …)` in `HttpShelfRepository`, so the screen gets `BadResponseException('shelf: field "pagesRead": expected num, got String')` and shows ErrorView ("The server sent something we could not read"). No red screen. |

## 2. A real crash found on the emulator (fixed before 1.0.0)

Tap "Add to my shelf" on the detail screen → nothing happens. Logcat:

```
E flutter : Unhandled Exception: type 'MaterialPageRoute<Object?>' is not a subtype of type 'Route<ShelfEntry?>?' in type cast
E flutter : #0  NavigatorState._routeNamed (package:flutter/src/widgets/navigator.dart:4707)
E flutter : #1  NavigatorState.pushNamed (package:flutter/src/widgets/navigator.dart:4776)
E flutter : #2  Navigator.pushNamed (package:flutter/src/widgets/navigator.dart:1931)
E flutter : #3  AddToShelfButton._add (package:reading_tracker/features/catalogue/add_to_shelf_button.dart:18)
E flutter : #4  AddToShelfButton.build.<anonymous closure> (package:reading_tracker/features/catalogue/add_to_shelf_button.dart:43)
E flutter : #5  _InkResponseState.handleTap (package:flutter/src/material/ink_well.dart:1224)
```

| | |
|---|---|
| **Message** | a failed **type cast** of a Route: `MaterialPageRoute<Object?>` is not a `Route<ShelfEntry?>`. |
| **First own frame** | `#3 add_to_shelf_button.dart:18`: `Navigator.pushNamed<ShelfEntry>(` (a release build logs only the line, no column). |
| **Path** | `#5` tap → `#4` onPressed (line 43) → `#3` `_add` → `#2…#0` `pushNamed` → `_routeNamed` casts what `onGenerateRoute` returned. |
| **Cause & fix** | `App._route` built every route as `MaterialPageRoute<Object?>`. Now each route has its result type (`MaterialPageRoute<ShelfEntry>` for the form). Guarded by `test/core/app/app_test.dart`, which was red before the fix. |

## 3. Another one found the same way: notify during build

`HomeShell.initState` called `CatalogueModel.load()`, which runs `notifyListeners()` synchronously:
*"setState() or markNeedsBuild() called during build"*, first own frame `home_shell.dart` `initState`.
In release builds the body stayed gray. Fixed by starting the loads in `addPostFrameCallback`.
Guarded by `test/core/app/home_shell_test.dart`.

## Obfuscated release traces

Release builds use `--obfuscate --split-debug-info=symbols/<version>`. A trace from the phone is
decoded with the symbols of **the same version**:

```
flutter symbolize -i crash.txt -d symbols/1.0.0+1/app.android-arm64.symbols
```
