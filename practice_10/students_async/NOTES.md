# Practice 10 — The Data Arrives Later

The line after `await` runs later. Every level below is one place where
"later" bites, and the one line that handles it.

## Level 1: A fake API that fails — and the order of events

Experiment in `main()` before `runApp`:

```dart
print('A');
Future.delayed(const Duration(seconds: 2), () => print('B'));
print('C');
final api = FakeApi();
api.fetchStudents().then((l) => print('${l.length} students'));
```

**Predicted:** `A`, `C`, `fetchStudents #1`, the first frame, then after two
seconds `B` and `6 students`. `Future.delayed` does not block; it only
schedules a callback.

**Actual:**

```
A
C
fetchStudents #1
<first frame of the app>
B            (≈2 s later)
6 students
```

`main()` ran to the end without waiting. The event loop drew the screen, and
the two callbacks came in later as events. `B` comes before `6 students`
because its timer was registered first.

**Three calls in a row.** The first two print `6 students`. The third prints
`Unhandled exception: Instance of 'NoConnectionException'`, and the app keeps
running as if nothing happened. Nobody awaited that Future, so nobody saw the
error (see Level 5).

One catch: if `fetchStudents` checks the shared `calls` field *after* the
`await`, all three parallel calls fail. All three do `calls++` before any of
them wakes up, so each one sees `calls == 3`. The fix is to keep this call's
own number in a local variable (`final call = ++calls;`) and check
`call % 3`. That is "later" biting again.

**`sleep` instead of `await`:** `sleep(const Duration(seconds: 2))` from
`dart:io` blocks the thread. The first frame does not appear for two seconds,
because the loop is blocked, not waiting. The `await` is back and the
experiments are deleted from `main()`.

## Level 2: Four states by hand

With `if (!mounted) return;` removed, open the screen and press Back within
two seconds:

```
setState() called after dispose(): _StudentsScreenState#5d2e3(lifecycle state: defunct, not mounted)
```

The response arrived at a State that was already gone. With the guards back,
the console stays silent.

## Level 3: FutureBuilder done right

- The Future is a field set in `initState`. Flipping the Switch ten times
  leaves a single `fetchStudents #1` in the console, and the list never
  flickers (covered by a test in `test/widget_test.dart`).
- `future: _api.fetchStudents()` inline in `build` gives a spinner on every
  flip, the console counts `#2 #3 #4 …`, and the third one fails. One request
  per rebuild.
- If the `hasData` check comes before `hasError` and the server is down, you
  get a spinner forever. `hasError` has to be checked first.

## Level 4: A countdown that stops

**Version B with `_sub.cancel()` in `dispose`:** Back at 7, and the console
stops at `tick 7`.

**Version B without `cancel()`:** Back at 7. One second later:

```
setState() called after dispose(): _CountdownBState#8dfed(lifecycle state: defunct, not mounted)
tick 6
setState() called after dispose(): _CountdownBState#8dfed(lifecycle state: defunct, not mounted)
tick 5
…
tick 0
```

It is the same error as Level 2, from a different messenger. The generator
keeps ticking all the way to 0 with nobody on screen. That is the leak.

**Version A (StreamBuilder):** there is no `cancel()` anywhere in our code.
Back at 7, and the console stops. StreamBuilder cancelled the subscription for
us when it was disposed.

## Level 5: Errors that do not vanish

The AI version is `onPressed: () { _api.save(n); Navigator.pop(context); }`.
`flutter analyze` flags it with `unawaited_futures`. On the failing call the
screen pops anyway, and the console says:

```
Unhandled Exception: Bad state: server rejected 6
```

**The user saw a success.**

The honest version awaits `save` inside `try / on StateError` and checks
`context.mounted` after the await. It pops only on success and shows a
SnackBar with `e.message` only on failure. While the request is in flight, the
button is disabled and shows a small spinner (`_saving`), so a fast double tap
sends one request, not two.
