import 'package:flutter/material.dart';

import '../../core/links/open_link.dart';
import 'book.dart';
import 'book_detail.dart';

/// The nested parts of the work: description, subjects, links.
class BookDetailBody extends StatelessWidget {
  const BookDetailBody({super.key, required this.book, required this.detail});

  final Book book;
  final BookDetail detail;

  Uri get _recommend => Uri(
    scheme: 'mailto',
    query:
        'subject=${Uri.encodeComponent('Read this: ${book.title}')}'
        '&body=${Uri.encodeComponent(book.webUrl.toString())}',
  );

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(detail.description ?? 'No description.', style: text.bodyMedium),
        const SizedBox(height: 12),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [for (final s in detail.topSubjects) Chip(label: Text(s))],
        ),
        const SizedBox(height: 12),
        for (final link in detail.links)
          if (link.uri case final uri?)
            ListTile(
              leading: const Icon(Icons.link),
              title: Text(link.title),
              subtitle: Text(uri.host),
              onTap: () => openLink(context, uri),
            ),
        ListTile(
          leading: const Icon(Icons.open_in_browser),
          title: const Text('Open on openlibrary.org'),
          onTap: () => openLink(context, book.webUrl),
        ),
        ListTile(
          leading: const Icon(Icons.mail_outline),
          title: const Text('Recommend by email'),
          onTap: () => openLink(context, _recommend),
        ),
      ],
    );
  }
}
