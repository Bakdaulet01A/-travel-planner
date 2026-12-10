import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/env.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  /// Created once here, never in build.
  late final Future<PackageInfo> _info = PackageInfo.fromPlatform();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: FutureBuilder<PackageInfo>(
        future: _info,
        builder: (context, snapshot) {
          final info = snapshot.data;
          final version = info == null
              ? '…'
              : '${info.version} (${info.buildNumber})';
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _row('App', info?.appName ?? 'Travel Planner'),
              _row('Version', version),
              _row('Build mode', Env.buildMode),
              _row('Environment', Env.name),
              _row('Trips host', Env.useFakes ? 'fake repositories' : Env.host),
              _row('Catalogue host', Env.countriesHost),
              _row('Auth host', Env.authHost),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () => showLicensePage(
                  context: context,
                  applicationName: 'Travel Planner',
                  applicationVersion: version,
                ),
                icon: const Icon(Icons.description_outlined),
                label: const Text('Open-source licences'),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _row(String label, String value) => ListTile(
    title: Text(label),
    trailing: Text(value, style: Theme.of(context).textTheme.titleSmall),
  );
}
