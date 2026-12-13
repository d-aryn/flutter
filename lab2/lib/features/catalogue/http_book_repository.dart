import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import '../../core/api/json_parse.dart';
import 'book.dart';
import 'book_cache.dart';
import 'book_detail.dart';
import 'book_list.dart';
import 'book_repository.dart';
import 'book_subject.dart';

/// Open Library. The search runs on the server (`q`, `subject`, `limit`) —
/// the app never downloads "everything" and filters it.
class HttpBookRepository implements BookRepository {
  HttpBookRepository(this._api, this._cache, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final ApiClient _api;
  final BookCache _cache;
  final DateTime Function() _clock;

  static const pageSize = 30;

  @override
  Future<BookList> search({
    required String query,
    required BookSubject subject,
  }) async {
    final key = '${subject.apiValue}|${query.trim().toLowerCase()}';
    try {
      final items = await _fetch(query.trim(), subject);
      await _cache.save(key, items, _clock());
      return BookList(items);
    } on NoConnectionException {
      final saved = await _cache.load(key);
      if (saved == null) rethrow;
      return saved;
    }
  }

  Future<List<Book>> _fetch(String query, BookSubject subject) async {
    final json = await _api.get('/search.json', {
      if (query.isNotEmpty) 'q': query,
      'subject': subject.apiValue,
      'fields': Book.fields,
      'limit': '$pageSize',
    });
    return parseJson('search.json', () {
      final docs = (json as Map<String, dynamic>)['docs'] as List<dynamic>;
      return [for (final d in docs) Book.fromJson(d as Map<String, dynamic>)];
    });
  }

  @override
  Future<BookDetail> getById(String id) async {
    final json = await _api.get('/works/$id.json');
    return parseJson(
      'works/$id',
      () => BookDetail.fromJson(json as Map<String, dynamic>),
    );
  }
}
