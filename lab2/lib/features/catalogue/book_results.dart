import 'package:flutter/material.dart';

import 'book.dart';
import 'book_card.dart';
import 'book_tile.dart';

/// The data state: a list on a phone, a grid from 600 px — decided by the
/// space this widget actually gets (LayoutBuilder), not the screen size.
class BookResults extends StatelessWidget {
  const BookResults({super.key, required this.books, required this.onRefresh});

  final List<Book> books;
  final Future<void> Function() onRefresh;

  static const gridBreakpoint = 600.0;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth >= gridBreakpoint) {
            return GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 360,
                mainAxisExtent: 124,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: books.length,
              itemBuilder: (_, i) => BookCard(book: books[i]),
            );
          }
          return ListView.builder(
            itemCount: books.length,
            itemBuilder: (_, i) => BookTile(book: books[i]),
          );
        },
      ),
    );
  }
}
