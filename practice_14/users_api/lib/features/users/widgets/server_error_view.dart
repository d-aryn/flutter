import 'package:flutter/material.dart';

import 'message_view.dart';

class ServerErrorView extends StatelessWidget {
  const ServerErrorView(this.status, {required this.onRetry, super.key});

  final int status;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) => MessageView(
    icon: Icons.cloud_off,
    text: 'The server is having trouble ($status).\nTry again in a moment.',
    onRetry: onRetry,
  );
}
