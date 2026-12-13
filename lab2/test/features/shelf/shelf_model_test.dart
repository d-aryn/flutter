import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/features/shelf/fake_shelf_repository.dart';
import 'package:reading_tracker/features/shelf/reading_status.dart';
import 'package:reading_tracker/features/shelf/shelf_entry.dart';
import 'package:reading_tracker/features/shelf/shelf_model.dart';

void main() {
  late FakeShelfRepository repo;
  late ShelfModel m;
  final draft = ShelfEntry(
    bookId: 'OL1W',
    title: 'Abc',
    totalPages: 100,
    startedOn: DateTime(2026, 11, 1),
  );

  setUp(() {
    repo = FakeShelfRepository(delay: Duration.zero);
    m = ShelfModel(repo);
  });

  test('data: load gets the server list', () async {
    await m.load();
    expect(m.count, 2);
    expect(m.error, isNull);
    expect(m.loading, isFalse);
  });

  test('NoConnection: the error is kept for the screen', () async {
    repo.failWith = const NoConnectionException();
    await m.load();
    expect(m.error, isA<NoConnectionException>());
    expect(m.items, isEmpty);
  });

  test('create: the list gets the server copy (with its id)', () async {
    await m.load();
    final saved = await m.save(draft);
    expect(saved?.id, '3');
    expect(m.items.last.id, '3');
  });

  test('a double tap on Save sends one request', () async {
    await m.load();
    final first = m.save(draft);
    final second = await m.save(draft);
    await first;
    expect(second, isNull);
    expect(repo.calls['POST'], 1);
  });

  test('a book cannot be added twice', () async {
    await m.load();
    await m.save(draft);
    expect(m.containsBook('OL1W'), isTrue);
    expect(m.save(draft), throwsA(isA<BadRequestException>()));
    expect(repo.calls['POST'], 1);
  });

  test(
    'a failed delete keeps the entry: the list follows the server',
    () async {
      await m.load();
      repo.failWith = const ServerException(500);
      await expectLater(m.delete('1'), throwsA(isA<ServerException>()));
      expect(m.items.map((e) => e.id), contains('1'));
      repo.failWith = null;
      await m.delete('1');
      expect(m.items.map((e) => e.id), isNot(contains('1')));
    },
  );

  test('visible: sorted by title, filtered, server order untouched', () async {
    await m.load();
    await m.save(draft); // "Abc"
    final serverOrder = m.items.map((e) => e.title).toList();
    expect(m.visible.map((e) => e.title), [
      'Abc',
      'Dune',
      'Pride and Prejudice',
    ]);
    expect(m.items.map((e) => e.title), serverOrder);
    m.setFilter(ReadingStatus.finished);
    expect(m.visible.single.title, 'Pride and Prejudice');
  });
}
