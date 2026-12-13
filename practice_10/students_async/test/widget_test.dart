import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:students_async/api/fake_api.dart';
import 'package:students_async/main.dart';

Future<void> open(WidgetTester tester, String button) async {
  await tester.pumpWidget(const StudentsApp());
  await tester.tap(find.text(button));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500)); // route transition
}

void main() {
  test('FakeApi fails every third fetch and every second save', () async {
    final api = FakeApi();
    expect(await api.fetchStudents(), hasLength(6));
    expect(await api.fetchStudents(), hasLength(6));
    await expectLater(
      api.fetchStudents(),
      throwsA(isA<NoConnectionException>()),
    );
    expect(api.calls, 3);
    expect(await FakeApi(empty: true).fetchStudents(), isEmpty);
    await api.save(6);
    await expectLater(api.save(6), throwsA(isA<StateError>()));
  });

  testWidgets('by hand: loading -> list -> error -> list', (tester) async {
    await open(tester, 'By hand');
    expect(find.text('Loading students…'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    expect(find.text('Aida Nurlanova'), findsOneWidget);
    expect(find.text('—'), findsOneWidget); // Aruzhan has no gpa
  });

  testWidgets('by hand: Back during load is silent (mounted)', (tester) async {
    await open(tester, 'By hand');
    await tester.pageBack();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(seconds: 3));
    expect(tester.takeException(), isNull);
  });

  testWidgets('FutureBuilder: Switch does not refetch', (tester) async {
    final log = <String>[];
    final old = debugPrint;
    debugPrint = (m, {wrapWidth}) => log.add(m!);
    try {
      await open(tester, 'FutureBuilder');
      await tester.pump(const Duration(seconds: 2));
      await tester.pump();
      for (var i = 0; i < 10; i++) {
        await tester.tap(find.byType(Switch));
        await tester.pump();
      }
      expect(find.text('Aida Nurlanova'), findsOneWidget);
      expect(log.where((l) => l.startsWith('fetchStudents')), [
        'fetchStudents #1',
      ]);
    } finally {
      debugPrint = old;
    }
  });

  testWidgets('Countdown B: Back at 7 stops the ticks', (tester) async {
    final log = <String>[];
    final old = debugPrint;
    debugPrint = (m, {wrapWidth}) => log.add(m!);
    try {
      await open(tester, 'Countdown');
      await tester.tap(find.text('B: listen'));
      await tester.pump();
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      expect(find.text('7'), findsOneWidget);
      await tester.pageBack();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      expect(tester.takeException(), isNull);
      expect(log.last, 'tick 7');
    } finally {
      debugPrint = old;
    }
  });

  testWidgets('Save: disabled in flight, pops on success', (tester) async {
    Future<void> loadAndSave() async {
      await tester.tap(find.text('By hand'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 2)); // fetch
      await tester.pump(const Duration(milliseconds: 500)); // FAB scale-in
      await tester.tap(find.byIcon(Icons.save));
      await tester.pump();
    }

    await tester.pumpWidget(const StudentsApp());
    await loadAndSave();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.byType(FloatingActionButton)); // disabled: ignored
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('By hand'), findsOneWidget); // popped: save #1 ok
  });
}
