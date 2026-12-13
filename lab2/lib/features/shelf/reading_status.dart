/// Where a book is on the shelf. Stored on the server by [name].
enum ReadingStatus {
  wantToRead('Want to read'),
  reading('Reading'),
  finished('Finished');

  const ReadingStatus(this.label);

  final String label;

  /// An unknown value from the server is a FormatException (→ bad response),
  /// not an ArgumentError from `byName`.
  static ReadingStatus fromJson(String value) {
    for (final s in values) {
      if (s.name == value) return s;
    }
    throw FormatException('field "status": unknown value "$value"');
  }
}
