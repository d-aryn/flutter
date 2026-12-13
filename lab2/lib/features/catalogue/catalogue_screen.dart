import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/empty_view.dart';
import '../../core/widgets/list_state_view.dart';
import '../../core/widgets/stale_banner.dart';
import 'book_results.dart';
import 'catalogue_model.dart';
import 'subject_chips.dart';

class CatalogueScreen extends StatefulWidget {
  const CatalogueScreen({super.key});

  @override
  State<CatalogueScreen> createState() => _CatalogueScreenState();
}

class _CatalogueScreenState extends State<CatalogueScreen> {
  late final _search = TextEditingController(
    text: context.read<CatalogueModel>().query,
  );

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() {
    _search.clear();
    context.read<CatalogueModel>().submit('');
  }

  @override
  Widget build(BuildContext context) {
    final m = context.watch<CatalogueModel>();
    final savedAt = m.savedAt;
    return Scaffold(
      appBar: AppBar(title: const Text('Catalogue')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
            child: _SearchField(controller: _search, onClear: _clear),
          ),
          SubjectChips(
            selected: m.subject,
            onSelected: (s) => context.read<CatalogueModel>().setSubject(s),
          ),
          if (m.loading && m.items.isNotEmpty) const LinearProgressIndicator(),
          if (savedAt != null)
            StaleBanner(
              savedAt: savedAt,
              onRetry: () => context.read<CatalogueModel>().load(),
            ),
          Expanded(
            child: ListStateView(
              loading: m.loading,
              error: m.error,
              isEmpty: m.items.isEmpty,
              onRetry: () => context.read<CatalogueModel>().load(),
              empty: EmptyView(
                icon: Icons.search_off,
                message:
                    'No ${m.subject.label.toLowerCase()} books match '
                    '"${m.query}".',
                actionLabel: 'Clear the search',
                onAction: _clear,
              ),
              data: (context) => BookResults(
                books: m.items,
                onRefresh: () => context.read<CatalogueModel>().load(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller, required this.onClear});

  final TextEditingController controller;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        hintText: 'Search by title or author (3+ letters)',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: IconButton(
          tooltip: 'Clear',
          icon: const Icon(Icons.clear),
          onPressed: onClear,
        ),
        border: const OutlineInputBorder(),
        isDense: true,
      ),
      textInputAction: TextInputAction.search,
      // debounced in the model; Done searches at once
      onChanged: (t) => context.read<CatalogueModel>().typed(t),
      onSubmitted: (t) => context.read<CatalogueModel>().submit(t),
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
    );
  }
}
