import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'book.dart';
import 'book_list.dart';

/// The last good list, as JSON, in Documents (not Temporary: the OS may
/// empty that one at any time). Stored with the search it answered and the
/// moment it was saved.
class BookCache {
  BookCache({Future<Directory> Function()? directory})
    : _directory = directory ?? getApplicationDocumentsDirectory;

  final Future<Directory> Function() _directory;

  static const _fileName = 'catalogue_cache.json';

  Future<File> _file() async {
    final dir = await _directory();
    return File('${dir.path}${Platform.pathSeparator}$_fileName');
  }

  Future<void> save(String key, List<Book> items, DateTime savedAt) async {
    final file = await _file();
    await file.writeAsString(
      jsonEncode({
        'key': key,
        'savedAt': savedAt.toIso8601String(),
        'items': [for (final b in items) b.toJson()],
      }),
    );
  }

  /// null when nothing was saved for [key], or the file is unreadable.
  Future<BookList?> load(String key) async {
    final file = await _file();
    if (!await file.exists()) return null;
    try {
      final json =
          jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      if (json['key'] != key) return null;
      return BookList([
        for (final e in json['items'] as List<dynamic>)
          Book.fromJson(e as Map<String, dynamic>),
      ], savedAt: DateTime.parse(json['savedAt'] as String));
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }
}
