import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

import '../../core/env.dart';
import '../settings/settings_model.dart';

/// Which build am I holding? Version and build number come from pubspec
/// (through Gradle / Info.plist), the rest is baked in at build time.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const mode = kReleaseMode
      ? 'release'
      : kProfileMode
      ? 'profile'
      : 'debug';

  @override
  Widget build(BuildContext context) {
    final devHost = context.watch<SettingsModel>().devHost;
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: FutureBuilder<PackageInfo>(
        future: PackageInfo.fromPlatform(),
        builder: (context, snapshot) {
          final info = snapshot.data;
          if (info == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return ListView(
            children: [
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: Text(info.appName),
                subtitle: Text('Version ${info.version} (${info.buildNumber})'),
              ),
              const ListTile(
                leading: Icon(Icons.build_outlined),
                title: Text('Build mode'),
                subtitle: Text(mode),
              ),
              const ListTile(
                leading: Icon(Icons.layers_outlined),
                title: Text('Environment'),
                subtitle: Text(Env.name),
              ),
              const ListTile(
                leading: Icon(Icons.dns_outlined),
                title: Text('API host'),
                subtitle: Text(Env.host),
              ),
              if (Env.useFakes)
                const ListTile(
                  leading: Icon(Icons.cloud_off),
                  title: Text('Data'),
                  subtitle: Text('fakes (USE_FAKES) — no network'),
                ),
              if (kDebugMode && devHost != null)
                ListTile(
                  leading: const Icon(Icons.developer_mode),
                  title: const Text('Developer host override'),
                  subtitle: Text(devHost),
                ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.description_outlined),
                title: const Text('Open-source licences'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: info.appName,
                  applicationVersion: '${info.version} (${info.buildNumber})',
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
