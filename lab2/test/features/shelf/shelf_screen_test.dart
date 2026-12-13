import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/features/shelf/fake_shelf_repository.dart';
import 'package:reading_tracker/features/shelf/shelf_model.dart';
import 'package:reading_tracker/features/shelf/shelf_screen.dart';

void main() {
  testWidgets('error state, then Retry shows the shelf', (tester) async {
    final repo = FakeShelfRepository(delay: Duration.zero)
      ..failWith = const NoConnectionException();
    final model = ShelfModel(repo);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: model,
        child: const MaterialApp(home: ShelfScreen()),
      ),
    );
    unawaited(model.load());
    await tester.pumpAndSettle();

    expect(find.textContaining('No connection'), findsOneWidget);
    repo.failWith = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Dune'), findsOneWidget);
    expect(find.text('Pride and Prejudice'), findsOneWidget);
  });

  testWidgets('delete asks first; Cancel keeps the entry', (tester) async {
    final repo = FakeShelfRepository(delay: Duration.zero);
    final model = ShelfModel(repo);
    unawaited(model.load());
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: model,
        child: const MaterialApp(home: ShelfScreen()),
      ),
    );
    await tester.pumpAndSettle();
    // the list is sorted by title: Dune is the first menu
    await tester.tap(find.byIcon(Icons.more_vert).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Remove "Dune"'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(repo.calls['DELETE'], isNull);
    expect(find.text('Dune'), findsOneWidget);
  });
}
