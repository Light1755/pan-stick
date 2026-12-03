import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/app_controller.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.controller});
  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final messenger = ScaffoldMessenger.of(context);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('Settings', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text(
          'Preferences and records are stored locally on this device. No account, cloud sync, ads, analytics, or network calls.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 20),
        Card(
          child: Column(
            children: [
              SwitchListTile(
                title: const Text('Dark mode'),
                subtitle: const Text(
                  'Use dark colors. System accessibility still applies.',
                ),
                value: controller.settings.darkMode,
                onChanged: controller.setDarkMode,
              ),
              SwitchListTile(
                title: const Text('Reduced motion'),
                subtitle: const Text('Disable app animations.'),
                value: controller.settings.reducedMotion,
                onChanged: controller.setReducedMotion,
              ),
              SwitchListTile(
                title: const Text('Replacement warnings'),
                subtitle: const Text(
                  'Highlight permanent damage and safe replacement advice.',
                ),
                value: controller.settings.showReplacementWarnings,
                onChanged: controller.setShowReplacementWarnings,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.copy_outlined),
                title: const Text('Copy local backup JSON'),
                subtitle: Text(
                  '${controller.events.length} saved event(s); copied to clipboard.',
                ),
                onTap: () async {
                  await Clipboard.setData(
                    ClipboardData(text: controller.exportJson()),
                  );
                  if (!context.mounted) {
                    return;
                  }
                  messenger.showSnackBar(
                    const SnackBar(content: Text('Local backup JSON copied.')),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete_outline),
                title: const Text('Clear local events'),
                subtitle: const Text(
                  'Requires confirmation. Settings are kept.',
                ),
                onTap: () => _confirmClear(context, controller, messenger),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: const ListTile(
            leading: Icon(Icons.lock_outline),
            title: Text('Privacy'),
            subtitle: Text(
              'All records are local. No secrets, tokens, account data, network telemetry, or external calls. Clearing events cannot recover unexported data.',
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'PanStick 1.0.0+1 • Flutter Android/Web • Original offline triage app.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  Future<void> _confirmClear(
    BuildContext context,
    AppController controller,
    ScaffoldMessengerState messenger,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear local events?'),
        content: const Text(
          'This permanently removes all saved sticking events on this device. Copy a backup first if needed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    final ok = await controller.clearEvents();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          ok ? 'Local events cleared.' : 'Could not clear local events.',
        ),
      ),
    );
  }
}
