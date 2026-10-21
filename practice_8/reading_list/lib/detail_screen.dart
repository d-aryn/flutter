import 'package:flutter/material.dart';

import 'models/book.dart';

enum BookAction { toggleRead, delete }

class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key, required this.book});

  final Book book;

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Delete '${book.title}'?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (!context.mounted) return;
    if (confirmed == true) Navigator.of(context).pop(BookAction.delete);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final year = book.year;
    return Scaffold(
      appBar: AppBar(title: const Text('Book')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(book.title, style: text.headlineSmall),
            const SizedBox(height: 8),
            Text(book.author, style: text.titleMedium),
            const SizedBox(height: 16),
            Text('${book.pages} pages', style: text.bodyLarge),
            Text(
              year == null ? 'Year unknown' : 'Year $year',
              style: text.bodyLarge,
            ),
            Text(book.read ? 'Read' : 'Not read yet', style: text.bodyLarge),
            const SizedBox(height: 24),
            Row(
              children: [
                FilledButton(
                  onPressed: () =>
                      Navigator.of(context).pop(BookAction.toggleRead),
                  child: Text(book.read ? 'Mark as unread' : 'Mark as read'),
                ),
                const SizedBox(width: 12),
                OutlinedButton(
                  onPressed: () => _confirmDelete(context),
                  child: const Text('Delete'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
