import 'package:flutter/material.dart';

import 'message_view.dart';

class OfflineView extends StatelessWidget {
  const OfflineView({required this.onRetry, super.key});

  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) => MessageView(
    icon: Icons.wifi_off,
    text: 'No connection.\nCheck your network and try again.',
    onRetry: onRetry,
  );
}
