import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/env.dart';

/// Version, build mode, environment, hosts, licences.
class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  /// debug / profile / release — of the binary that is running.
  static String get mode => kReleaseMode
      ? 'release'
      : kProfileMode
      ? 'profile'
      : 'debug';

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  // created once, not in build
  final _info = PackageInfo.fromPlatform();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: FutureBuilder<PackageInfo>(
        future: _info,
        builder: (context, snap) {
          final info = snap.data;
          return ListView(
            children: [
              _Row('App', info?.appName ?? '…'),
              _Row(
                'Version',
                info == null ? '…' : '${info.version} (${info.buildNumber})',
              ),
              _Row('Build mode', AboutScreen.mode),
              const _Row('Environment', Env.name),
              _Row('Host', Env.host),
              const _Row('Catalogue', Env.catalogueHost),
              const _Row('Sign-in', Env.authHost),
              ListTile(
                leading: const Icon(Icons.description_outlined),
                title: const Text('Licences'),
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: info?.appName,
                  applicationVersion: info?.version,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) =>
      ListTile(title: Text(label), subtitle: Text(value));
}
