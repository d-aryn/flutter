import '../../core/api/json_read.dart';
import 'reading_status.dart';

/// One book on the user's shelf — a row of the CRUD backend.
class ShelfEntry {
  const ShelfEntry({
    this.id = '',
    this.bookId,
    required this.title,
    this.author,
    this.coverId,
    this.status = ReadingStatus.wantToRead,
    this.pagesRead = 0,
    required this.totalPages,
    this.rating,
    this.review = '',
    required this.startedOn,
  });

  /// '' until the server has assigned one.
  final String id;

  /// The Open Library work id; null for a book typed in by hand.
  final String? bookId;
  final String title;
  final String? author;
  final int? coverId;
  final ReadingStatus status;
  final int pagesRead;
  final int totalPages;

  /// 1…5, or null when not rated yet.
  final int? rating;
  final String review;
  final DateTime startedOn;

  factory ShelfEntry.fromJson(Map<String, dynamic> json) => ShelfEntry(
    id: _id(json['id']),
    bookId: json.opt<String>('bookId'),
    title: json.req<String>('title'),
    author: json.opt<String>('author'),
    coverId: json.opt<num>('coverId')?.toInt(),
    status: ReadingStatus.fromJson(json.req<String>('status')),
    pagesRead: json.req<num>('pagesRead').toInt(),
    totalPages: json.req<num>('totalPages').toInt(),
    rating: json.opt<num>('rating')?.toInt(),
    review: json.opt<String>('review') ?? '',
    startedOn: DateTime.parse(json.req<String>('startedOn')),
  );

  /// MockAPI sends "7", json-server sends 7.
  static String _id(Object? v) => switch (v) {
    final String s => s,
    final num n => n.toInt().toString(),
    _ => throw FormatException('field "id": expected String, got $v'),
  };

  Map<String, dynamic> toJson() => {
    if (id.isNotEmpty) 'id': id,
    'bookId': bookId,
    'title': title,
    'author': author,
    'coverId': coverId,
    'status': status.name,
    'pagesRead': pagesRead,
    'totalPages': totalPages,
    'rating': rating,
    'review': review,
    'startedOn': startedOn.toIso8601String(),
  };

  ShelfEntry copyWith({
    String? id,
    String? title,
    String? author,
    ReadingStatus? status,
    int? pagesRead,
    int? totalPages,
    int? Function()? rating,
    String? review,
    DateTime? startedOn,
  }) => ShelfEntry(
    id: id ?? this.id,
    bookId: bookId,
    title: title ?? this.title,
    author: author ?? this.author,
    coverId: coverId,
    status: status ?? this.status,
    pagesRead: pagesRead ?? this.pagesRead,
    totalPages: totalPages ?? this.totalPages,
    rating: rating == null ? this.rating : rating(),
    review: review ?? this.review,
    startedOn: startedOn ?? this.startedOn,
  );

  // ── derived values: computed here, never in build ──

  bool get isNew => id.isEmpty;

  /// 0.0…1.0 for the progress bar; a finished book is always 1.0.
  double get progress {
    if (status == ReadingStatus.finished) return 1;
    if (totalPages <= 0) return 0;
    return (pagesRead / totalPages).clamp(0, 1).toDouble();
  }

  int get percent => (progress * 100).round();

  int get pagesLeft => status == ReadingStatus.finished
      ? 0
      : (totalPages - pagesRead).clamp(0, totalPages);

  Uri? get coverUrl => coverId == null
      ? null
      : Uri.https('covers.openlibrary.org', '/b/id/$coverId-S.jpg');
}
