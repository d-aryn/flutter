import 'book.dart';

/// A page of the catalogue and where it came from.
class BookList {
  const BookList(this.items, {this.savedAt});

  final List<Book> items;

  /// Non-null only when [items] is the saved copy because the network
  /// is gone — the screen shows the stale banner exactly then.
  final DateTime? savedAt;

  bool get fromCache => savedAt != null;
}
