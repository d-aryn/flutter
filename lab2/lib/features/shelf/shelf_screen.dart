import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app/routes.dart';
import '../../core/widgets/empty_view.dart';
import '../../core/widgets/list_state_view.dart';
import 'entry_form_args.dart';
import 'shelf_entry.dart';
import 'shelf_model.dart';
import 'shelf_tile.dart';
import 'status_chips.dart';

class ShelfScreen extends StatelessWidget {
  const ShelfScreen({super.key});

  Future<void> _add(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final saved = await Navigator.pushNamed<ShelfEntry>(
      context,
      Routes.entryForm,
      arguments: EntryFormArgs.empty(DateUtils.dateOnly(DateTime.now())),
    );
    if (saved == null || !context.mounted) return;
    messenger.showSnackBar(SnackBar(content: Text('Added "${saved.title}".')));
  }

  @override
  Widget build(BuildContext context) {
    final m = context.watch<ShelfModel>();
    final visible = m.visible;
    return Scaffold(
      appBar: AppBar(title: const Text('My shelf')),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add a book',
        onPressed: () => _add(context),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          StatusChips(
            selected: m.filter,
            onSelected: (s) => context.read<ShelfModel>().setFilter(s),
          ),
          if (m.loading && m.items.isNotEmpty) const LinearProgressIndicator(),
          Expanded(
            child: ListStateView(
              loading: m.loading,
              error: m.error,
              isEmpty: visible.isEmpty,
              onRetry: () => context.read<ShelfModel>().load(),
              empty: m.filter == null
                  ? EmptyView(
                      message:
                          'Your shelf is empty. Add a book from the '
                          'catalogue or type one in.',
                      actionLabel: 'Add a book',
                      onAction: () => _add(context),
                    )
                  : EmptyView(
                      message: 'Nothing is "${m.filter?.label}" yet.',
                      actionLabel: 'Show all',
                      onAction: () =>
                          context.read<ShelfModel>().setFilter(null),
                    ),
              data: (_) => RefreshIndicator(
                onRefresh: () => context.read<ShelfModel>().load(),
                child: ListView.builder(
                  padding: const EdgeInsets.only(bottom: 88),
                  itemCount: visible.length,
                  itemBuilder: (_, i) => ShelfTile(entry: visible[i]),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
