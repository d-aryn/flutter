import 'package:flutter/material.dart';

class MessageView extends StatelessWidget {
  const MessageView({
    required this.icon,
    required this.text,
    this.title,
    this.onRetry,
    super.key,
  });

  final IconData icon;
  final String? title;
  final String text;
  final Future<void> Function()? onRetry;

  @override
  Widget build(BuildContext context) {
    final retry = onRetry;
    final t = title;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: Theme.of(context).colorScheme.error),
            const SizedBox(height: 16),
            if (t != null) ...[
              Text(t, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
            ],
            Text(text, textAlign: TextAlign.center),
            if (retry != null) ...[
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: retry,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
