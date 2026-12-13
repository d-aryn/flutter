import 'dart:async';

import '../../core/api/api_exception.dart';
import 'reading_status.dart';
import 'shelf_entry.dart';
import 'shelf_repository.dart';

/// The shelf in memory: deterministic ids ("1", "2", …), a fixed seed,
/// and failure on demand through [failWith]. Behaves like the server:
/// it assigns ids, answers 404 for an unknown id, returns its own copy.
class FakeShelfRepository implements ShelfRepository {
  FakeShelfRepository({
    List<ShelfEntry>? seed,
    this.delay = const Duration(milliseconds: 300),
  }) {
    for (final e in seed ?? defaultSeed) {
      final id = '${++_lastId}';
      _rows[id] = e.copyWith(id: id);
    }
  }

  final Duration delay;
  final _rows = <String, ShelfEntry>{};
  int _lastId = 0;

  /// The next calls throw this until it is set back to null.
  ApiException? failWith;

  /// Requests by method — tests prove "one tap, one request".
  final calls = <String, int>{};

  static final defaultSeed = [
    ShelfEntry(
      bookId: 'OL893414W',
      title: 'Dune',
      author: 'Frank Herbert',
      status: ReadingStatus.reading,
      pagesRead: 210,
      totalPages: 604,
      startedOn: DateTime(2026, 10, 1),
    ),
    ShelfEntry(
      bookId: 'OL66554W',
      title: 'Pride and Prejudice',
      author: 'Jane Austen',
      status: ReadingStatus.finished,
      pagesRead: 432,
      totalPages: 432,
      rating: 5,
      review: 'Better every time.',
      startedOn: DateTime(2026, 9, 3),
    ),
  ];

  Future<void> _wait(String method) async {
    calls[method] = (calls[method] ?? 0) + 1;
    await Future<void>.delayed(delay);
    if (failWith case final e?) throw e;
  }

  @override
  Future<List<ShelfEntry>> getAll() async {
    await _wait('GET');
    return _rows.values.toList();
  }

  @override
  Future<ShelfEntry> getById(String id) async {
    await _wait('GET');
    return _rows[id] ?? (throw NotFoundException('shelf/$id'));
  }

  @override
  Future<ShelfEntry> create(ShelfEntry draft) async {
    await _wait('POST');
    final id = '${++_lastId}';
    return _rows[id] = draft.copyWith(id: id);
  }

  @override
  Future<ShelfEntry> update(ShelfEntry entry) async {
    await _wait('PUT');
    if (!_rows.containsKey(entry.id)) {
      throw NotFoundException('shelf/${entry.id}');
    }
    return _rows[entry.id] = entry;
  }

  @override
  Future<void> delete(String id) async {
    await _wait('DELETE');
    if (_rows.remove(id) == null) throw NotFoundException('shelf/$id');
  }
}
