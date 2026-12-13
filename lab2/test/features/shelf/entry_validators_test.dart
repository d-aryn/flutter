import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/features/shelf/entry_validators.dart';

void main() {
  test('title is required', () {
    expect(EntryValidators.title('  '), isNotNull);
    expect(EntryValidators.title('Dune'), isNull);
  });

  test('pages read cannot exceed total pages (a cross-field rule)', () {
    expect(
      EntryValidators.pagesRead('700', '604'),
      'The book has only 604 pages',
    );
    expect(EntryValidators.pagesRead('604', '604'), isNull);
    expect(EntryValidators.pagesRead('-1', '604'), isNotNull);
    expect(EntryValidators.pagesRead('abc', '604'), isNotNull);
  });

  test('a start date in the future is refused', () {
    final today = DateTime(2026, 11, 26);
    expect(EntryValidators.startedOn(DateTime(2026, 11, 27), today), isNotNull);
    expect(EntryValidators.startedOn(today, today), isNull);
    expect(EntryValidators.startedOn(null, today), isNotNull);
  });
}
