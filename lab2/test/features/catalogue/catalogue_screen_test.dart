import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/features/catalogue/book_subject.dart';
import 'package:reading_tracker/features/catalogue/catalogue_model.dart';
import 'package:reading_tracker/features/catalogue/catalogue_screen.dart';
import 'package:reading_tracker/features/catalogue/fake_book_repository.dart';

void main() {
  testWidgets('error state with the status, then Retry shows the data', (
    tester,
  ) async {
    final repo = FakeBookRepository(delay: Duration.zero)
      ..failWith = const ServerException(503);
    final model = CatalogueModel(repo, subject: BookSubject.fantasy);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: model,
        child: const MaterialApp(home: CatalogueScreen()),
      ),
    );
    unawaited(model.load());
    await tester.pumpAndSettle();

    expect(find.textContaining('503'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    repo.failWith = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('The Lord of the Rings'), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
  });

  testWidgets('a grid from 600 px, a list below', (tester) async {
    final model = CatalogueModel(
      FakeBookRepository(delay: Duration.zero),
      subject: BookSubject.fantasy,
    );
    unawaited(model.load());
    Future<void> pumpAt(double width) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: model,
          child: const MaterialApp(home: CatalogueScreen()),
        ),
      );
      await tester.pumpAndSettle();
    }

    addTearDown(tester.view.reset);
    await pumpAt(400);
    expect(find.byType(GridView), findsNothing);
    await pumpAt(800);
    expect(find.byType(GridView), findsOneWidget);
  });
}
