# Practice 9 — Put It High, Subscribe Low

## Level 1: Lift it up

**Adding `total` to the badge the honest way.** The total is computed in the
owner (`_ShellState._total`) and passed down as a parameter through every widget
on the way to the badge. The change touched:

- 2 constructors — `BooksScreen` (new `total` field, only to hand it on) and
  `CartBadge` (new `total` field, shown as `Text('$total ₸')`)
- 3 files — `lib/main.dart` (`_total` getter + `BooksScreen(..., total: _total)`),
  `lib/books_screen.dart` (field, constructor, `CartBadge(..., total: total)`),
  `lib/cart_badge.dart` (field, constructor, the `Text`)

`BooksScreen` never shows the total — it only carries it. Every widget on the
path from the owner to the badge has to know about a value it does not use.

**Rebuilds after one tap on Add:** 7 lines — `BooksScreen build` + 6 × `row …`.
One `setState` in `Shell` rebuilt the whole screen and every row, not just the
row that changed and the badge.

## Level 2: A model with no widgets

`Cart` runs without a screen. Before `runApp` (add two books, add the first one
again, remove one) the console printed `1 items, 3100 ₸` — the duplicate `add`
returned `false` and did nothing. `cart.items.add(books[0])` from outside throws
`Unsupported operation: Cannot add to an unmodifiable list`: only `add` can
change the cart, and `add` always notifies.

## Level 3: Two ways to get the verb wrong

**The loud one** — `context.watch<Cart>().add(b)` in the Add button's `onPressed`:

```
Tried to listen to a value exposed with provider, from outside of the widget tree.

This is likely caused by an event handler (like a button's onPressed) that called
Provider.of without passing `listen: false`.

To fix, write:
Provider.of<Cart>(context, listen: false);

It is unsupported because may pointlessly rebuild the widget associated to the
event handler, when the widget tree doesn't care about the value.

The context used was: BookRow(dependencies: [_InheritedProviderScope<Cart?>])
```

**The silent one** — `context.read<Cart>().count` in `CartBadge.build`: no error,
no warning, it compiles and runs. After adding two books the buttons say Added,
but the badge still says **0** — forever. Nobody told provider "I depend on the
cart", so nobody rebuilds the badge.

## Level 4: Rebuild counts

Three presses on **+** in the Cart screen (quantity changes, count does not):

| Badge uses | `badge build` lines |
|---|---|
| `context.watch<Cart>().count` | **3** — rebuilt on every notify although the number stayed 2 |
| `context.select<Cart, int>((c) => c.count)` | **0** |

Removing a book with `select`: `badge build` printed **once** (the count changed).

Moving the watch up on purpose — `context.watch<Cart>()` in `BooksScreen.build`:
three presses on + in the *Cart* screen printed `BooksScreen build` 3 times and
**18** row lines (6 rows × 3), on a screen that is not even visible. With the
subscriptions low (each row uses `select` on "am I in the cart?") the same three
presses print **0** row lines. Subscribe where the value is shown, not where it
is convenient.

The total next to the badge is its own small widget `_CartTotal` that selects
`total`, so it can change on every + without rebuilding the badge. On the Cart
screen the total line is a `Consumer<Cart>` whose `const` receipt icon is passed
in as `child` — built once and reused on every notify.

(Counts measured with the `debugPrint` lines in `CartBadge.build`,
`BooksScreen.build` and `BookRow.build`.)

## Where does it live?

| Value | Home | Why |
|---|---|---|
| The cart | **provided** | Two routes (Books and Cart) read and change it; it lives in a `ChangeNotifierProvider` above `MaterialApp`. |
| Search text in the Books AppBar | **ephemeral** | Only `BooksScreen` uses it to filter its own list; a `String` in its `State` with `setState`. Nobody else cares, and it is fine to lose it when the screen goes away. |
| Cart total expanded / collapsed | **ephemeral** | Pure UI state of one widget on one screen; a `bool` in that widget's `State`. |
| Theme mode (dark-mode switch) | **provided** | `MaterialApp` reads it at the very top, but the switch sits deep in some settings screen. Lifting it would mean passing the value and a callback through every constructor in between (Level 1 showed the cost), so it goes into a provider above `MaterialApp`, like the cart. |
