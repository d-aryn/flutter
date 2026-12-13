import 'package:flutter/material.dart';

/// Shown only when the list on screen is the saved copy because the
/// network is gone.
class StaleBanner extends StatelessWidget {
  const StaleBanner({super.key, required this.savedAt, required this.onRetry});

  final DateTime savedAt;
  final VoidCallback onRetry;

  /// "just now", "5 min ago", "2 h ago", "3 d ago".
  static String age(Duration d) {
    if (d.inMinutes < 1) return 'just now';
    if (d.inHours < 1) return '${d.inMinutes} min ago';
    if (d.inDays < 1) return '${d.inHours} h ago';
    return '${d.inDays} d ago';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ago = age(DateTime.now().difference(savedAt));
    return MaterialBanner(
      backgroundColor: scheme.tertiaryContainer,
      leading: const Icon(Icons.cloud_off),
      content: Text('Offline — showing the list saved $ago.'),
      actions: [TextButton(onPressed: onRetry, child: const Text('Retry'))],
    );
  }
}
