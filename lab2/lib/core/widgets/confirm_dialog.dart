import 'package:flutter/material.dart';

/// Asks a yes/no question; true only when the user said yes.
/// Dismissing the dialog (tap outside, back) counts as no.
Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String yes,
  String? body,
}) async {
  final answer = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: body == null ? null : Text(body),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(yes),
        ),
      ],
    ),
  );
  return answer ?? false;
}
