import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/features/catalogue/book_subject.dart';
import 'package:reading_tracker/features/catalogue/catalogue_model.dart';
import 'package:reading_tracker/features/catalogue/fake_book_repository.dart';

void main() {
  test('data: load fills items, clears loading and error', () async {
    final m = CatalogueModel(
      FakeBookRepository(delay: Duration.zero),
      subject: BookSubject.fantasy,
    );
    await m.load();
    expect(m.items, hasLength(3));
    expect(m.loading, isFalse);
    expect(m.error, isNull);
  });

  test('NoConnection: the error is kept, the list is empty', () async {
    final repo = FakeBookRepository(delay: Duration.zero)
      ..failWith = const NoConnectionException();
    final m = CatalogueModel(repo, subject: BookSubject.fantasy);
    await m.load();
    expect(m.error, isA<NoConnectionException>());
    expect(m.items, isEmpty);
  });

  test('typing is debounced: five keystrokes, one request', () {
    fakeAsync((async) {
      final repo = FakeBookRepository(delay: Duration.zero);
      final m = CatalogueModel(repo, subject: BookSubject.fantasy);
      for (final t in ['d', 'dr', 'dra', 'drag', 'dragon']) {
        m.typed(t);
        async.elapse(const Duration(milliseconds: 100));
      }
      async.elapse(CatalogueModel.debounce);
      async.flushMicrotasks();
      expect(repo.calls, 1);
      expect(m.query, 'dragon');
      expect(m.items.single.title, 'The Eyes of the Dragon');
    });
  });

  test('a query shorter than 3 letters is not sent', () async {
    final repo = FakeBookRepository(delay: Duration.zero);
    final m = CatalogueModel(repo, subject: BookSubject.fantasy);
    await m.submit('du');
    expect(repo.calls, 0);
  });

  test('a late answer to an older search is ignored', () {
    fakeAsync((async) {
      final repo = FakeBookRepository(delay: const Duration(seconds: 1));
      final m = CatalogueModel(repo, subject: BookSubject.fantasy);
      m.load(); // fantasy, answers at t=1s
      async.elapse(const Duration(milliseconds: 500));
      m.setSubject(BookSubject.mystery); // answers at t=1.5s
      async.elapse(const Duration(milliseconds: 600)); // the fantasy answer
      expect(m.items, isEmpty, reason: 'the old fantasy list must not show');
      expect(m.loading, isTrue);
      async.elapse(const Duration(seconds: 1));
      expect(m.items.single.title, 'Murder on the Orient Express');
    });
  });
}
