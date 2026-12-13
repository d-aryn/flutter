import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'shelf_model.dart';

/// The shelf icon with the number of entries.
class ShelfCountBadge extends StatelessWidget {
  const ShelfCountBadge({super.key, required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    // select, not watch: this badge rebuilds only when the COUNT changes —
    // not when `saving`, `loading`, the filter or one entry's pages change.
    final count = context.select<ShelfModel, int>((m) => m.count);
    if (kDebugMode) debugPrint('ShelfCountBadge build: $count');
    return Badge.count(
      count: count,
      isLabelVisible: count > 0,
      child: Icon(icon),
    );
  }
}
