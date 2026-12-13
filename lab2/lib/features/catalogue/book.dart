import '../../core/api/json_read.dart';

/// One search result from Open Library (`/search.json` → `docs[]`).
/// Immutable; everything optional on the server is `T?` here.
class Book {
  const Book({
    required this.id,
    required this.title,
    this.authors = const [],
    this.firstPublishYear,
    this.coverId,
    this.editionCount = 0,
    this.pages,
    this.rating,
  });

  /// `OL893414W` — the last segment of `/works/OL893414W`.
  final String id;
  final String title;
  final List<String> authors;
  final int? firstPublishYear;
  final int? coverId;
  final int editionCount;
  final int? pages;
  final double? rating;

  /// The fields asked for in `?fields=` — the server sends only these.
  static const fields =
      'key,title,author_name,first_publish_year,cover_i,edition_count,'
      'number_of_pages_median,ratings_average';

  factory Book.fromJson(Map<String, dynamic> json) => Book(
    id: json.req<String>('key').split('/').last,
    title: json.req<String>('title'),
    authors: json.listOf<String>('author_name'),
    firstPublishYear: json.opt<num>('first_publish_year')?.toInt(),
    coverId: json.opt<num>('cover_i')?.toInt(),
    editionCount: json.opt<num>('edition_count')?.toInt() ?? 0,
    pages: json.opt<num>('number_of_pages_median')?.toInt(),
    rating: json.opt<num>('ratings_average')?.toDouble(),
  );

  Map<String, dynamic> toJson() => {
    'key': '/works/$id',
    'title': title,
    'author_name': authors,
    'first_publish_year': firstPublishYear,
    'cover_i': coverId,
    'edition_count': editionCount,
    'number_of_pages_median': pages,
    'ratings_average': rating,
  };

  Book copyWith({String? title, List<String>? authors, int? pages}) => Book(
    id: id,
    title: title ?? this.title,
    authors: authors ?? this.authors,
    firstPublishYear: firstPublishYear,
    coverId: coverId,
    editionCount: editionCount,
    pages: pages ?? this.pages,
    rating: rating,
  );

  // ── derived values: computed here, never in build ──

  String get author => authors.isEmpty ? 'Unknown author' : authors.join(', ');

  /// `null` when the book has no cover → the screen draws a placeholder.
  Uri? coverUrl({String size = 'M'}) => coverId == null
      ? null
      : Uri.https('covers.openlibrary.org', '/b/id/$coverId-$size.jpg');

  Uri get webUrl => Uri.https('openlibrary.org', '/works/$id');
}
