import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/links/open_link.dart';
import '../../core/storage/secure_store.dart';
import 'user.dart';

class UserDetailScreen extends StatelessWidget {
  const UserDetailScreen(this.user, {super.key});

  final User user;

  @override
  Widget build(BuildContext context) {
    final a = user.address;
    final website = user.website;
    final phone = user.phoneDigits;
    return Scaffold(
      appBar: AppBar(title: Text(user.name)),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.alternate_email),
            title: Text(user.email),
            subtitle: Text('@${user.username}'),
            trailing: const Icon(Icons.mail_outline),
            onTap: user.email.isEmpty
                ? null
                : () => openLink(
                    context,
                    Uri(scheme: 'mailto', path: user.email),
                  ),
          ),
          ListTile(
            leading: const Icon(Icons.phone),
            title: Text(user.phone.isEmpty ? '—' : user.phone),
            subtitle: Text(phone),
            trailing: const Icon(Icons.call),
            onTap: phone.isEmpty
                ? null
                : () => openLink(context, Uri(scheme: 'tel', path: phone)),
          ),
          ListTile(
            leading: const Icon(Icons.language),
            title: Text(website ?? '—'),
            trailing: const Icon(Icons.open_in_new),
            onTap: website == null || website.isEmpty
                ? null
                : () => openLink(context, Uri.parse('https://$website')),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.home),
            title: Text('${a.street}, ${a.suite}'),
            subtitle: Text('${a.city} ${a.zipcode}'),
          ),
          ListTile(
            leading: const Icon(Icons.place),
            title: Text('${a.geo.lat}, ${a.geo.lng}'),
            subtitle: const Text('lat, lng'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.business),
            title: Text(user.company.name),
            subtitle: Text(user.company.catchPhrase),
          ),
          if (kDebugMode) ...[
            const Divider(),
            ListTile(
              leading: const Icon(Icons.key),
              title: const Text('Copy token to clipboard'),
              subtitle: const Text('debug builds only — proves the header'),
              onTap: () => _copyToken(context),
            ),
          ],
        ],
      ),
    );
  }

  /// Debug only: copies, never prints.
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
}
