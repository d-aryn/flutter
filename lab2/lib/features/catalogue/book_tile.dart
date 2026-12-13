import 'package:flutter/material.dart';

import '../../core/app/routes.dart';
import 'book.dart';
import 'book_cover.dart';

/// One book in the phone layout (a list).
class BookTile extends StatelessWidget {
  const BookTile({super.key, required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    final year = book.firstPublishYear;
    return ListTile(
      leading: BookCover(url: book.coverUrl(size: 'S'), width: 40),
      title: Text(book.title, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: Text(year == null ? book.author : '${book.author} · $year'),
      trailing: const Icon(Icons.chevron_right),
      onTap: () =>
          Navigator.pushNamed(context, Routes.bookDetail, arguments: book),
    );
  }
}
