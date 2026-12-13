import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/features/shelf/reading_status.dart';
import 'package:reading_tracker/features/shelf/shelf_entry.dart';

void main() {
  final valid = <String, dynamic>{
    'id': '7',
    'bookId': 'OL893414W',
    'title': 'Dune',
    'author': 'Frank Herbert',
    'coverId': null,
    'status': 'reading',
    'pagesRead': 151,
    'totalPages': 604.0, // a double where an int is expected
    'rating': null,
    'review': '',
    'startedOn': '2026-10-01T00:00:00.000',
  };

  test('fromJson reads a valid row; null stays null', () {
    final e = ShelfEntry.fromJson(valid);
    expect(e.id, '7');
    expect(e.status, ReadingStatus.reading);
    expect(e.totalPages, 604);
    expect(e.rating, isNull);
    expect(e.startedOn, DateTime(2026, 10, 1));
  });

  test('an int id (json-server) is read too', () {
    expect(ShelfEntry.fromJson({...valid, 'id': 7}).id, '7');
  });

  test('a wrong type is a FormatException naming the field', () {
    expect(
      () => ShelfEntry.fromJson({...valid, 'pagesRead': '151'}),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains('pagesRead'),
        ),
      ),
    );
  });

  test('an unknown status is a FormatException, not an ArgumentError', () {
    expect(
      () => ShelfEntry.fromJson({...valid, 'status': 'lost'}),
      throwsFormatException,
    );
  });

  test('round-trips', () {
    final e = ShelfEntry.fromJson(valid);
    expect(ShelfEntry.fromJson(e.toJson()).toJson(), e.toJson());
  });

  test('derived: progress, percent, pages left', () {
    final e = ShelfEntry.fromJson(valid);
    expect(e.progress, closeTo(0.25, 0.001));
    expect(e.percent, 25);
    expect(e.pagesLeft, 453);
    final done = e.copyWith(status: ReadingStatus.finished);
    expect(done.progress, 1);
    expect(done.pagesLeft, 0);
    expect(e.copyWith(totalPages: 0).progress, 0, reason: 'no divide by 0');
  });
}
