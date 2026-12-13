import 'package:flutter/material.dart';

import 'book.dart';
import 'book_cover.dart';

/// Cover, title, authors and the numbers from the search result.
class BookHeader extends StatelessWidget {
  const BookHeader({super.key, required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final rating = book.rating;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BookCover(url: book.coverUrl(size: 'L'), width: 110),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(book.title, style: text.titleLarge),
              const SizedBox(height: 4),
              Text(book.author, style: text.titleSmall),
              const SizedBox(height: 8),
              if (book.firstPublishYear case final y?)
                Text('First published $y'),
              Text('${book.editionCount} editions'),
              if (book.pages case final p?) Text('≈ $p pages'),
              if (rating != null) Text('★ ${rating.toStringAsFixed(1)}'),
            ],
          ),
        ),
      ],
    );
  }
}
