import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Hands [uri] to another app. launchUrl answers with a bool —
/// false means no app on this device can open it, and the user is told so.
Future<void> openLink(BuildContext context, Uri uri) async {
  final messenger = ScaffoldMessenger.of(context);
  bool ok;
  try {
    ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } on Exception {
    ok = false;
  }
  if (!ok) {
    messenger.showSnackBar(
      SnackBar(content: Text('No app can open this ($uri)')),
    );
  }
}
