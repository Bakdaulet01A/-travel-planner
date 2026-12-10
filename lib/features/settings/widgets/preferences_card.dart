import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../settings_model.dart';

/// Dark mode and the default catalogue region, saved in shared_preferences.
class PreferencesCard extends StatelessWidget {
  const PreferencesCard({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    return Card(
      child: Column(
        children: [
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode_outlined),
            title: const Text('Dark mode'),
            value: settings.darkMode,
            onChanged: (value) =>
                context.read<SettingsModel>().setDarkMode(value),
          ),
          ListTile(
            leading: const Icon(Icons.public_rounded),
            title: const Text('Default region'),
            trailing: DropdownButton<String?>(
              value: settings.defaultRegion,
              underline: const SizedBox.shrink(),
              items: [
                const DropdownMenuItem(child: Text('All')),
                for (final region in SettingsModel.regions)
                  DropdownMenuItem(value: region, child: Text(region)),
              ],
              onChanged: (value) =>
                  context.read<SettingsModel>().setDefaultRegion(value),
            ),
          ),
        ],
      ),
    );
  }
}
