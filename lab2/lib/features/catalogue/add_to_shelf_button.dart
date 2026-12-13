import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app/routes.dart';
import '../shelf/entry_form_args.dart';
import '../shelf/shelf_entry.dart';
import '../shelf/shelf_model.dart';
import 'book.dart';

/// "Add to my shelf" — or "On your shelf" when it is already there.
class AddToShelfButton extends StatelessWidget {
  const AddToShelfButton({super.key, required this.book});

  final Book book;

  Future<void> _add(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final saved = await Navigator.pushNamed<ShelfEntry>(
      context,
      Routes.entryForm,
      arguments: EntryFormArgs.fromBook(book),
    );
    if (saved == null || !context.mounted) return;
    messenger.showSnackBar(
      SnackBar(content: Text('"${saved.title}" is on your shelf.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    // select: rebuild only when THIS book's membership changes, not on
    // every change of the shelf (a save in flight, a filter…)
    final onShelf = context.select<ShelfModel, bool>(
      (m) => m.containsBook(book.id),
    );
    if (onShelf) {
      return const OutlinedButton(
        onPressed: null,
        child: Text('On your shelf'),
      );
    }
    return FilledButton.icon(
      onPressed: () => _add(context),
      icon: const Icon(Icons.bookmark_add_outlined),
      label: const Text('Add to my shelf'),
    );
  }
}
