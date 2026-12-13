import 'package:flutter/foundation.dart';

class Student {
  const Student({required this.name, required this.group, this.gpa});
  final String name;
  final String group;
  final double? gpa;
}

class NoConnectionException implements Exception {}

const _seed = [
  Student(name: 'Aida Nurlanova', group: 'IT-2301', gpa: 3.7),
  Student(name: 'Dias Seitkali', group: 'IT-2301', gpa: 3.1),
  Student(name: 'Aruzhan Bek', group: 'IT-2302'),
  Student(name: 'Timur Alibekov', group: 'IT-2302', gpa: 2.9),
  Student(name: 'Dana Omarova', group: 'IT-2303', gpa: 3.9),
  Student(name: 'Alikhan Kairatuly', group: 'IT-2303', gpa: 3.4),
];

// Level 1: the API that does not exist yet. It must feel like a
// network: slow, and sometimes down.
class FakeApi {
  FakeApi({this.empty = false});
  final bool empty; // true -> the server has no students
  int calls = 0; // how many times fetchStudents() ran
  int saves = 0; // how many times save() ran

  Future<List<Student>> fetchStudents() async {
    // Remember *this* call's number: after the await, `calls` may already
    // have been bumped by calls that started in the meantime.
    final call = ++calls;
    debugPrint('fetchStudents #$call');
    await Future.delayed(const Duration(seconds: 2));
    if (call % 3 == 0) throw NoConnectionException();
    return empty ? const [] : _seed;
  }

  Future<void> save(int value) async {
    final call = ++saves;
    await Future.delayed(const Duration(seconds: 1));
    if (call % 2 == 0) throw StateError('server rejected $value');
  }
}
