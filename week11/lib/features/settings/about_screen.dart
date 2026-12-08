import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

import '../../core/env.dart';
import 'settings_model.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  final Future<PackageInfo> _packageInfo = PackageInfo.fromPlatform();

  @override
  Widget build(BuildContext context) {
    const mode = kReleaseMode
        ? 'release'
        : kProfileMode
        ? 'profile'
        : 'debug';
    final hostOverride = kDebugMode
        ? context.watch<SettingsModel>().hostOverride
        : null;
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: ListView(
        children: [
          FutureBuilder<PackageInfo>(
            future: _packageInfo,
            builder: (context, snapshot) {
              final info = snapshot.data;
              final version = switch (info) {
                final package? =>
                  'Version ${package.version} (${package.buildNumber})',
                null when snapshot.hasError => 'Version unavailable',
                null => 'Loading version…',
              };
              return ListTile(title: Text(version));
            },
          ),
          const ListTile(title: Text('Build mode'), subtitle: Text(mode)),
          const ListTile(title: Text('Environment'), subtitle: Text(Env.name)),
          const ListTile(title: Text('API host'), subtitle: Text(Env.host)),
          if (hostOverride != null)
            ListTile(
              title: const Text('Developer API host override'),
              subtitle: Text(hostOverride),
            ),
          ListTile(
            title: const Text('Open source licenses'),
            onTap: () => showLicensePage(context: context),
          ),
        ],
      ),
    );
  }
}
