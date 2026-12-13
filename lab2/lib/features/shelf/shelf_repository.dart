import 'shelf_entry.dart';

/// The user's collection: full CRUD. Two implementations —
/// the MockAPI one and an in-memory fake, chosen in main.dart.
abstract interface class ShelfRepository {
  Future<List<ShelfEntry>> getAll();

  Future<ShelfEntry> getById(String id);

  /// [draft] has no id; the answer is the server's copy, with one.
  Future<ShelfEntry> create(ShelfEntry draft);

  Future<ShelfEntry> update(ShelfEntry entry);

  Future<void> delete(String id);
}
