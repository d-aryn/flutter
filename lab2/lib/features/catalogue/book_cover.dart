import 'package:flutter/material.dart';

/// A cover from covers.openlibrary.org, or a placeholder when there is
/// none (or it fails to load — offline, fakes).
class BookCover extends StatelessWidget {
  const BookCover({super.key, required this.url, this.width = 48});

  final Uri? url;
  final double width;

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      width: width,
      height: width * 1.5,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Icon(Icons.menu_book, size: width / 2),
    );
    final u = url;
    if (u == null) return placeholder;
    return Image.network(
      u.toString(),
      width: width,
      height: width * 1.5,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => placeholder,
    );
  }
}
