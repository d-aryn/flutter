import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/app/routes.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/error_view.dart';
import '../catalogue/book_cover.dart';
import 'entry_form_args.dart';
import 'shelf_entry.dart';
import 'shelf_model.dart';

enum _Action { edit, delete }

/// One entry: progress, status, a menu with Edit and Delete.
class ShelfTile extends StatelessWidget {
  const ShelfTile({super.key, required this.entry});

  final ShelfEntry entry;

  Future<void> _edit(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final saved = await Navigator.pushNamed<ShelfEntry>(
      context,
      Routes.entryForm,
      arguments: EntryFormArgs(entry),
    );
    if (saved == null || !context.mounted) return;
    messenger.showSnackBar(SnackBar(content: Text('Saved "${saved.title}".')));
  }

  Future<void> _delete(BuildContext context) async {
    final shelf = context.read<ShelfModel>();
    final messenger = ScaffoldMessenger.of(context);
    final sure = await confirm(
      context,
      title: 'Remove "${entry.title}"?',
      body: 'It is deleted from the server too.',
      yes: 'Remove',
    );
    if (!sure) return;
    try {
      await shelf.delete(entry.id);
    } on ApiException catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(ErrorView.describe(e).text)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.select<ShelfModel, bool>(
      (m) => m.deleting.contains(entry.id),
    );
    return ListTile(
      enabled: !busy,
      leading: BookCover(url: entry.coverUrl, width: 40),
      title: Text(entry.title, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${entry.status.label} · ${entry.percent}%'
            '${entry.rating == null ? '' : ' · ★ ${entry.rating}'}',
          ),
          const SizedBox(height: 4),
          LinearProgressIndicator(value: entry.progress),
        ],
      ),
      onTap: () => _edit(context),
      trailing: busy
          ? const SizedBox.square(
              dimension: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : PopupMenuButton<_Action>(
              onSelected: (a) => switch (a) {
                _Action.edit => _edit(context),
                _Action.delete => _delete(context),
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: _Action.edit, child: Text('Edit')),
                PopupMenuItem(value: _Action.delete, child: Text('Delete')),
              ],
            ),
    );
  }
}
