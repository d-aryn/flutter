import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'reading_status.dart';
import 'shelf_entry.dart';
import 'shelf_repository.dart';

/// The shelf: the server's list, a filter, and what is in flight.
/// No BuildContext — errors of save/delete are rethrown to the screen.
class ShelfModel extends ChangeNotifier {
  ShelfModel(this._repo);

  final ShelfRepository _repo;

  /// In the server's order — never sorted in place.
  List<ShelfEntry> items = const [];
  ApiException? error;
  bool loading = false;
  bool saving = false;
  final Set<String> deleting = {};

  ReadingStatus? _filter;
  ReadingStatus? get filter => _filter;

  bool _disposed = false;

  // ── derived ──

  int get count => items.length;

  /// What the list shows: filtered, then sorted by title (a copy).
  List<ShelfEntry> get visible {
    final f = _filter;
    final list = [
      for (final e in items)
        if (f == null || e.status == f) e,
    ];
    list.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
    return list;
  }

  /// The rule "a book cannot be added twice".
  bool containsBook(String bookId) => items.any((e) => e.bookId == bookId);

  // ── actions ──

  Future<void> load() async {
    loading = true;
    error = null;
    _notify();
    try {
      items = await _repo.getAll();
    } on ApiException catch (e) {
      error = e;
    } finally {
      loading = false;
      _notify();
    }
  }

  void setFilter(ReadingStatus? f) {
    _filter = f;
    _notify();
  }

  /// Creates or updates; the list gets the server's copy. A second call
  /// while one is in flight sends nothing and returns null.
  Future<ShelfEntry?> save(ShelfEntry entry) async {
    if (saving) return null;
    final bookId = entry.bookId;
    if (entry.isNew && bookId != null && containsBook(bookId)) {
      throw const BadRequestException(
        409,
        'This book is already on your shelf.',
      );
    }
    saving = true;
    _notify();
    try {
      final saved = entry.isNew
          ? await _repo.create(entry)
          : await _repo.update(entry);
      items = entry.isNew
          ? [...items, saved]
          : [for (final e in items) e.id == saved.id ? saved : e];
      return saved;
    } finally {
      saving = false;
      _notify();
    }
  }

  /// Removed from the list only after the server said yes.
  Future<void> delete(String id) async {
    if (!deleting.add(id)) return;
    _notify();
    try {
      await _repo.delete(id);
      items = [
        for (final e in items)
          if (e.id != id) e,
      ];
    } finally {
      deleting.remove(id);
      _notify();
    }
  }

  /// On sign out: the next user must not see this list.
  void clear() {
    items = const [];
    error = null;
    _filter = null;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
