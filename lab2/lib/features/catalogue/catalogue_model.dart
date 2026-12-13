import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'book.dart';
import 'book_repository.dart';
import 'book_subject.dart';

/// The catalogue: a query, a subject, and the answer. No BuildContext.
class CatalogueModel extends ChangeNotifier {
  CatalogueModel(this._repo, {required this._subject});

  final BookRepository _repo;

  static const debounce = Duration(milliseconds: 400);

  /// Open Library refuses a `q` shorter than this (422).
  static const minQueryLength = 3;

  List<Book> items = const [];
  ApiException? error;
  bool loading = false;
  DateTime? savedAt;

  String _query = '';
  BookSubject _subject;
  Timer? _debounce;
  int _request = 0;
  bool _disposed = false;

  String get query => _query;
  BookSubject get subject => _subject;

  /// Only the answer to the latest request is shown: an older search that
  /// arrives late is ignored (and nothing is notified after dispose).
  Future<void> load() async {
    final id = ++_request;
    loading = true;
    error = null;
    _notify();
    try {
      final r = await _repo.search(query: _query, subject: _subject);
      if (id != _request || _disposed) return;
      items = r.items;
      savedAt = r.savedAt;
    } on ApiException catch (e) {
      if (id != _request || _disposed) return;
      error = e;
      items = const [];
      savedAt = null;
    } finally {
      if (id == _request) {
        loading = false;
        _notify();
      }
    }
  }

  /// Called on every keystroke: waits for a pause in typing.
  void typed(String text) {
    _debounce?.cancel();
    _debounce = Timer(debounce, () => submit(text));
  }

  /// Called on Done, or after the debounce.
  Future<void> submit(String text) async {
    _debounce?.cancel();
    final q = text.trim();
    if (q == _query) return;
    if (q.isNotEmpty && q.length < minQueryLength) return;
    _query = q;
    await load();
  }

  Future<void> setSubject(BookSubject s) async {
    if (s == _subject) return;
    _subject = s;
    await load();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _debounce?.cancel();
    super.dispose();
  }
}
