import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:health_tracker_app/features/settings/presentation/providers/settings_provider.dart';
import 'package:health_tracker_app/features/settings/presentation/widgets/export_button.dart';
import 'package:health_tracker_app/features/settings/presentation/widgets/settings_switch.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(settingsNotifierProvider);

    if (state.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          SettingsSwitch(
            title: 'Dark Mode',
            value: state.settings.darkMode,
            onChanged: (value) => ref
                .read(settingsNotifierProvider.notifier)
                .updateDarkMode(value),
          ),
          SettingsSwitch(
            title: 'Notifications',
            value: state.settings.notificationsEnabled,
            onChanged: (value) => ref
                .read(settingsNotifierProvider.notifier)
                .toggleNotifications(value),
          ),
          SettingsSwitch(
            title: 'Offline Sync',
            value: state.settings.offlineSyncEnabled,
            onChanged: (value) {
              // Future: Toggle isolates
            },
          ),
          ListTile(
            title: Text('Language: ${state.settings.language}'),
            trailing: const Icon(Icons.language),
            onTap: () {
              // Future: Picker
            },
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: ExportButton(
              onPressed: () =>
                  ref.read(settingsNotifierProvider.notifier).exportData(),
            ),
          ),
          if (state.error != null) ...[
            ListTile(
              title: Text(state.error!),
              leading: const Icon(Icons.error, color: Colors.red),
            ),
          ],
        ],
      ),
    );
  }
}
