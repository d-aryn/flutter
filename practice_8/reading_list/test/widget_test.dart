import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:reading_list/main.dart';

import 'package:reading_list/models/book.dart';

void main() {
  test('model helpers', () {
    expect(totalPages(seed), 1220);
    expect(unread(seed).length, 4);
    expect(authors(seed).length, 5);
    expect(
      Book.fromMap({'title': 'X', 'author': 'Y', 'pages': 10}).toString(),
      'X — Y, 10 pp.',
    );
    expect(
      seed[1].toString(),
      'Null Safety for Humans — B. Seitkali, 196 pp. (2022)',
    );
  });

  testWidgets('filter, detail and form flows', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 900));
    await tester.pumpWidget(const MyApp());
    expect(find.text('Reading list (5)'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Unread'));
    await tester.pump();
    expect(find.text('Reading list (4)'), findsOneWidget);
    await tester.tap(find.byType(Checkbox).first);
    await tester.pump();
    expect(find.text('Reading list (3)'), findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, 'All'));
    await tester.pump();

    await tester.tap(find.text('Constraints Go Down, Sizes Go Up'));
    await tester.pumpAndSettle();
    expect(find.text('Year unknown'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Year unknown'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();
    expect(find.text('Reading list (4)'), findsOneWidget);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(find.text('At least 2 characters'), findsOneWidget);
    expect(find.text('Author is required'), findsOneWidget);
    expect(find.text('A whole number above 0'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(0), 'New Book');
    await tester.enterText(find.byType(TextFormField).at(1), 'Me');
    await tester.enterText(find.byType(TextFormField).at(2), '100');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Reading list (5)'), findsOneWidget);
    expect(find.text('New Book'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
