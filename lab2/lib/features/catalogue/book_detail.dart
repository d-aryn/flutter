import '../../core/api/json_read.dart';
import 'book_link.dart';
import 'typed_value.dart';

/// Everything about one work (`/works/{id}.json`) — with nested objects:
/// `description` is either a String or a [TypedValue], `links` is a list of
/// [BookLink], `created` is a [TypedValue] holding a date.
class BookDetail {
  const BookDetail({
    required this.id,
    required this.title,
    this.description,
    this.subjects = const [],
    this.links = const [],
    this.created,
  });

  final String id;
  final String title;
  final String? description;
  final List<String> subjects;
  final List<BookLink> links;
  final DateTime? created;

  factory BookDetail.fromJson(Map<String, dynamic> json) {
    final created = json.opt<Map<String, dynamic>>('created');
    return BookDetail(
      id: json.req<String>('key').split('/').last,
      title: json.req<String>('title'),
      description: _text(json['description']),
      subjects: json.listOf<String>('subjects'),
      links: [
        for (final l in json.listOf<Map<String, dynamic>>('links'))
          BookLink.fromJson(l),
      ],
      created: created == null
          ? null
          : DateTime.parse(TypedValue.fromJson(created).value),
    );
  }

  /// The same field, two shapes on the wire.
  static String? _text(Object? v) => switch (v) {
    null => null,
    final String s => s,
    final Map<String, dynamic> m => TypedValue.fromJson(m).value,
    _ => throw FormatException(
      'field "description": expected String or object, got ${v.runtimeType}',
    ),
  };

  Map<String, dynamic> toJson() => {
    'key': '/works/$id',
    'title': title,
    'description': description,
    'subjects': subjects,
    'links': [for (final l in links) l.toJson()],
    if (created case final c?)
      'created': TypedValue(
        type: '/type/datetime',
        value: c.toIso8601String(),
      ).toJson(),
  };

  BookDetail copyWith({String? description}) => BookDetail(
    id: id,
    title: title,
    description: description ?? this.description,
    subjects: subjects,
    links: links,
    created: created,
  );

  /// The first few subjects; the rest are noise (`nyt:…`, `award:…`).
  List<String> get topSubjects =>
      subjects.where((s) => !s.contains(':')).take(8).toList();
}
