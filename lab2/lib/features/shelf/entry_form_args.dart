import '../catalogue/book.dart';
import 'shelf_entry.dart';

/// What the form opens with: an entry to edit, or a draft to create
/// (empty, or prefilled from a catalogue book).
class EntryFormArgs {
  const EntryFormArgs(this.entry);

  final ShelfEntry entry;

  factory EntryFormArgs.empty(DateTime today) =>
      EntryFormArgs(ShelfEntry(title: '', totalPages: 0, startedOn: today));

  factory EntryFormArgs.fromBook(Book book, [DateTime? today]) => EntryFormArgs(
    ShelfEntry(
      bookId: book.id,
      title: book.title,
      author: book.authors.isEmpty ? null : book.author,
      coverId: book.coverId,
      totalPages: book.pages ?? 0,
      startedOn: _day(today ?? DateTime.now()),
    ),
  );

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

  bool get isNew => entry.isNew;
}
