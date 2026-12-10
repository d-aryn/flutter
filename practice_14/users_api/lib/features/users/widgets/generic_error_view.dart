import 'package:flutter/material.dart';

import 'message_view.dart';

class GenericErrorView extends StatelessWidget {
  const GenericErrorView({super.key});

  @override
  Widget build(BuildContext context) => const MessageView(
    icon: Icons.bug_report,
    text: 'We could not read the server\'s answer.\nThis is a bug, not you.',
  );
}
