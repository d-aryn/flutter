import '../../core/api/json_read.dart';

/// One entry of a work's `links[]`: `{"title", "url", "type": {"key"}}`.
class BookLink {
  const BookLink({required this.title, required this.url});

  final String title;
  final String url;

  factory BookLink.fromJson(Map<String, dynamic> json) =>
      BookLink(title: json.req<String>('title'), url: json.req<String>('url'));

  Map<String, dynamic> toJson() => {'title': title, 'url': url};

  /// `null` when the server sent something that is not a web URL.
  Uri? get uri {
    final u = Uri.tryParse(url);
    return (u != null && (u.scheme == 'https' || u.scheme == 'http'))
        ? u
        : null;
  }
}
