import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/storage/secure_store.dart';

/// Debug builds only: copies the token to the clipboard — never prints it.
class CopyTokenTile extends StatelessWidget {
  const CopyTokenTile({super.key});

  Future<void> _copyToken(BuildContext context) async {
    final store = context.read<SecureStore>();
    final messenger = ScaffoldMessenger.of(context);
    final token = await store.readToken();
    if (token == null) {
      messenger.showSnackBar(const SnackBar(content: Text('No token stored')));
      return;
    }
    await Clipboard.setData(ClipboardData(text: token));
    messenger.showSnackBar(
      const SnackBar(content: Text('Token copied to clipboard')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.key),
      title: const Text('Copy token to clipboard'),
      subtitle: const Text('debug builds only — proves the header'),
      onTap: () => _copyToken(context),
    );
  }
}
