import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/env.dart';
import '../settings_model.dart';

/// Developer-only: pick the API host at runtime. Settings shows this tile
/// only behind kDebugMode, so a release build never contains a way to point
/// the app at another server.
class DevHostTile extends StatelessWidget {
  const DevHostTile({super.key});

  static const _hosts = [
    'jsonplaceholder.typicode.com',
    '10.0.2.2:8080', // the laptop, as the Android emulator sees it
    'example.invalid', // does not exist → the Offline view
  ];

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    return ListTile(
      leading: const Icon(Icons.developer_mode),
      title: const Text('Developer: API host'),
      subtitle: Text(settings.devHost ?? '${Env.host} (build default)'),
      onTap: () async {
        final picked = await showDialog<String>(
          context: context,
          builder: (context) => SimpleDialog(
            title: const Text('API host'),
            children: [
              SimpleDialogOption(
                onPressed: () => Navigator.pop(context, ''),
                child: const Text('${Env.host} (build default)'),
              ),
              for (final h in _hosts)
                SimpleDialogOption(
                  onPressed: () => Navigator.pop(context, h),
                  child: Text(h),
                ),
            ],
          ),
        );
        if (picked == null || !context.mounted) return;
        await settings.setDevHost(picked.isEmpty ? null : picked);
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Restart the app to use the new host')),
        );
      },
    );
  }
}
