import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/features/catalogue/book_detail.dart';

void main() {
  Map<String, dynamic> work(Object? description) => {
    'key': '/works/OL893414W',
    'title': 'Dune',
    'description': description,
    'subjects': ['Fiction', 'award:hugo_award=1966', 'Ecology'],
    'links': [
      {
        'title': 'Review',
        'url': 'https://nytimes.com/x',
        'type': {'key': '/type/link'},
      },
    ],
    'created': {
      'type': '/type/datetime',
      'value': '2009-12-09T06:52:50.872607',
    },
  };

  test('description as a plain String', () {
    expect(
      BookDetail.fromJson(work('A desert planet.')).description,
      'A desert planet.',
    );
  });

  test('description as a nested {type, value} object', () {
    final d = BookDetail.fromJson(
      work({'type': '/type/text', 'value': 'A desert planet.'}),
    );
    expect(d.description, 'A desert planet.');
    expect(d.links.single.uri?.host, 'nytimes.com');
    expect(d.created, DateTime(2009, 12, 9, 6, 52, 50, 872, 607));
    expect(d.topSubjects, ['Fiction', 'Ecology']);
  });

  test('a wrong type in a nested object names the field', () {
    final json = work(null)
      ..['links'] = [
        {'title': 'Review', 'url': 42},
      ];
    expect(
      () => BookDetail.fromJson(json),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains('"url"'),
        ),
      ),
    );
  });

  test('round-trips', () {
    final d = BookDetail.fromJson(work('x'));
    expect(BookDetail.fromJson(d.toJson()).toJson(), d.toJson());
  });
}
