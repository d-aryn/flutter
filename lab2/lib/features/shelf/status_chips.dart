import 'package:flutter/material.dart';

import 'reading_status.dart';

/// All · Want to read · Reading · Finished — drives ShelfModel.filter.
class StatusChips extends StatelessWidget {
  const StatusChips({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final ReadingStatus? selected;
  final ValueChanged<ReadingStatus?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Row(
        children: [
          for (final s in <ReadingStatus?>[null, ...ReadingStatus.values])
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(s?.label ?? 'All'),
                selected: s == selected,
                onSelected: (_) => onSelected(s),
              ),
            ),
        ],
      ),
    );
  }
}
