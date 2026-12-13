import 'package:flutter/material.dart';

import 'book_subject.dart';

class SubjectChips extends StatelessWidget {
  const SubjectChips({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final BookSubject selected;
  final ValueChanged<BookSubject> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          for (final s in BookSubject.values)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(s.label),
                selected: s == selected,
                onSelected: (_) => onSelected(s),
              ),
            ),
        ],
      ),
    );
  }
}
