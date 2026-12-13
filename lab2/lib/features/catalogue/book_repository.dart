import 'book_detail.dart';
import 'book_list.dart';
import 'book_subject.dart';

/// What the catalogue screens may ask for. Two implementations:
/// the Open Library one and an offline fake, chosen in main.dart.
abstract interface class BookRepository {
  /// [query] may be empty: then the subject alone is the search.
  Future<BookList> search({
    required String query,
    required BookSubject subject,
  });

  Future<BookDetail> getById(String id);
}
