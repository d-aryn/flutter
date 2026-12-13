# Interview answers

Three sentences each: definition, where I use it, one level deeper. Paths start in `lab2/lib/` unless
they say otherwise. A star (★) in the heading marks an answer that took more than 40 seconds or
started with "it depends".

## Twenty questions

### 1. StatelessWidget vs StatefulWidget

1. A StatelessWidget only depends on its constructor and context; a StatefulWidget has a State object that keeps values between builds.
2. `BookTile` (`lab2/lib/features/catalogue/book_tile.dart`) only shows a book, while `HomeShell` (`core/app/home_shell.dart`) keeps the selected tab in its State.
3. The widget itself is immutable in both cases: on a rebuild the widget is replaced, but the State object stays.

### 2. What does `const` do for a widget?

1. A `const` widget is created at compile time, and the same instance is reused.
2. In `core/app/home_shell.dart` the three tabs are a `const` list inside the `IndexedStack`.
3. When the parent rebuilds and gets the identical instance, Flutter skips that subtree, so switching a tab does not rebuild all three screens.

### 3. What is BuildContext?

1. BuildContext is the widget's place in the tree; it is really the Element.
2. I use it to find things above: `context.read<ShelfModel>()` in `features/shelf/shelf_screen.dart`.
3. It only looks up, never down or sideways, which is why the providers sit above `MaterialApp` in `main.dart`: every route can find them.

### 4. What are keys for?

1. A key tells Flutter which element a widget belongs to when widgets are rebuilt or moved.
2. In `features/shelf/entry_form_screen.dart` a `GlobalKey<FormState>` lets Save call `validate()` on the form.
3. Without keys Flutter matches children by type and position, so in a reordered list of stateful rows the state can end up on the wrong row.

### 5. Hot reload vs hot restart

1. Hot reload puts new code into the running app and keeps the state; hot restart starts the app again and loses it.
2. After a change in a `build` method I reload; after a change in `main()` in `lab2/lib/main.dart` I restart.
3. Hot reload runs `build` again but not `main()` or `initState`, so a change there seems to do nothing until a restart.

### 6. initState and dispose

1. `initState` runs once when the State is created, and `dispose` runs once when it is removed for good.
2. `features/catalogue/catalogue_screen.dart` disposes its search controller; `home_shell.dart` starts the first loads from `initState`.
3. `load()` calls `notifyListeners()` at once, which is not allowed during a build, so I start it in `addPostFrameCallback`.

### 7. How does layout work?

1. Constraints go down, sizes go up, and the parent sets the position.
2. `features/catalogue/book_results.dart` uses a `LayoutBuilder` to show a grid from 600 px and a list below.
3. `LayoutBuilder` gives the space this widget really gets, not the screen size, so it is also right in a split screen.

### 8. ListView vs ListView.builder

1. `ListView` gets all its children at once; `ListView.builder` builds only the rows near the visible area.
2. The shelf in `features/shelf/shelf_screen.dart` uses the builder; the form uses a plain `ListView`, because it is short.
3. A builder with `shrinkWrap: true` inside another scroll view loses this advantage, because it has to lay out every row.

### 9. setState vs provider

1. `setState` is for state that one widget owns; provider shares a model with many widgets below it.
2. The selected tab is `setState` in `home_shell.dart`, and the shelf is a `ShelfModel` provided in `main.dart`.
3. The question I ask is who else needs the value: the count is needed by the list and by the badge, so it cannot live in one screen.

### 10. watch / read / select

1. `watch` subscribes the widget to every change, `read` takes the model once without subscribing, and `select` subscribes to one value.
2. `shelf_screen.dart` watches in `build` and reads in callbacks, and `shelf_count_badge.dart` selects only the count.
3. `read` in `build` gives no error but the number never updates; in Practice 9 three quantity changes rebuilt the badge 3 times with `watch` and 0 times with `select`.

### 11. What is a ChangeNotifier?

1. It is a class that keeps state and tells its listeners when something changed.
2. `ShelfModel` in `features/shelf/shelf_model.dart` has the list, `loading`, `saving` and `error`, and no BuildContext.
3. Calling `notifyListeners()` after `dispose` is an error, so my models have a `_disposed` flag for answers that arrive late.

### 12. Future, async and await

1. A Future is a value that arrives later, and `await` pauses only this function until it is there.
2. `ApiClient._send` in `core/api/api_client.dart` awaits the response with a 10-second timeout.
3. Dart runs one event loop per isolate, so `await` does not make a second thread: a heavy calculation after it still freezes the screen.

### 13. Why is the future a field with FutureBuilder?

1. FutureBuilder shows the state of a Future that you give it; it does not start the work itself.
2. In `features/catalogue/book_detail_screen.dart`, `_detail` is created in `initState` and again only on Retry.
3. A future created inside `build` is a new request on every rebuild; in Practice 10 the counter printed `fetchStudents #2 #3 #4` while I only flipped a switch.

### 14. JSON int vs double

1. JSON has one number type, but Dart decodes `4` as `int` and `4.5` as `double`.
2. `Book.fromJson` in `features/catalogue/book.dart` reads the rating as `num` and calls `toDouble()`.
3. `as double` works until the server sends a round `4`, then it throws a TypeError, so the bug appears only with some data.

### 15. What is null safety?

1. A type cannot hold null unless it has a `?`, and the compiler checks it.
2. In `features/catalogue/book.dart` `title` is a `String`, but `coverId` is an `int?`, because not every book has a cover.
3. `!` turns the check off and can crash at run time, so server data goes through `req<T>` and `opt<T>` in `core/api/json_read.dart`.

### 16. final vs const

1. `final` is set once at run time; `const` is known at compile time.
2. In `core/api/api_client.dart` `host` is `final`, and `defaultTimeout` is `static const`.
3. A `final` list can still be changed with `add`, but a `const` list cannot, so `final` protects the variable, not the object.

### 17. How do you handle API errors?

1. I turn every failure into one typed exception, and the screen decides what to show.
2. `core/api/api_exception.dart` is a sealed class, and `core/widgets/error_view.dart` has a `switch` over it.
3. Because the class is sealed and the switch has no `default`, a new error type does not compile until it has its own message.

### 18. Why check `mounted` after `await`?

1. `mounted` says if the State is still in the tree.
2. `_save()` in `features/shelf/entry_form_screen.dart` checks it after the request and before `Navigator.pop`.
3. The user can press Back while we wait, and then `setState` throws "called after dispose"; I saw exactly that in Practice 10.

### 19. shared_preferences vs secure storage

1. shared_preferences keeps simple settings in plain form; secure storage uses the Keychain or Keystore for secrets.
2. Dark mode is in `features/account/settings_model.dart`, and the token is in `core/storage/secure_store.dart`.
3. Only the shelf's `ApiClient` gets the `SecureStore`, so the token is never sent to the public book API.

### 20. How do you test code that uses the network?

1. I give the class its dependency from outside, so a test can pass a fake.
2. `ApiClient` takes an `http.Client`, so `test/core/api/api_client_test.dart` uses a `MockClient`, and models take a repository interface.
3. The timeout test uses a fake clock, so it checks 10 seconds without waiting; all 56 tests run without a network.

## Three stories

### A bug in five beats

- **Symptom:** In Shelfie I tapped "Add to my shelf", and nothing happened. No red screen, no message.
- **Wrong first guess:** [my real first guess]
- **What found it:** Logcat on the emulator: `MaterialPageRoute<Object?>` is not a subtype of
  `Route<ShelfEntry?>`. The first line from my own code was `add_to_shelf_button.dart:18`, the `pushNamed` call.
- **The fix:** The app built every route as `MaterialPageRoute<Object?>`. Now each route has its own
  result type, `MaterialPageRoute<ShelfEntry>` for the form.
- **The habit:** When a button does nothing, I read the log down to the first line from my own package.
  Then I keep a test that was red before the fix (`lab2/test/core/app/app_test.dart`).

### A design decision

- **What I chose:** The repositories are behind interfaces, and `ApiClient` takes an `http.Client` from outside.
  `main.dart` is the only place that picks the real or the fake version.
- **The alternative:** Each model creates its own repository inside. It is less code at the start.
- **What it would have cost:** I could not test "no connection" without switching the real network off,
  and there would be no demo mode. Now one flag, `USE_FAKES=true`, runs the whole app offline.

### One thing I would do differently in Lab 2

- **What:** I would commit every step from the first day. Lab 2 reached GitHub as one commit, "lab 2".
- **Why:** A reviewer cannot see how the app grew, and I cannot go back to one step or find which
  change broke something. Next time: one small commit for each feature, with a message that names the change.
