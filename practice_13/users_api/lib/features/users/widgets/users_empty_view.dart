import 'package:flutter/material.dart';

/// No users to show: the server sent none, or none live in [city].
/// Scrollable, so pull-to-refresh still works on an empty list.
class UsersEmptyView extends StatelessWidget {
  const UsersEmptyView({this.city, super.key});

  final String? city;

  @override
  Widget build(BuildContext context) {
    final c = city;
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: SizedBox(
          height: box.maxHeight,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.people_outline, size: 64),
                const SizedBox(height: 16),
                Text(c == null ? 'No users yet' : 'No users in $c'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
