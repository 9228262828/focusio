import 'package:flutter/material.dart';
import '../services/app_service.dart';

class SettingsScreen extends StatelessWidget {
  final AppService service;

  const SettingsScreen({super.key, required this.service});

  void legal(BuildContext c, String title, List<String> rows) => Navigator.push(
    c,
    MaterialPageRoute(
      builder: (_) => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: rows.map((x) {
            final p = x.split('|');
            return ExpansionTile(
              title: Text(p[0]),
              childrenPadding: const EdgeInsets.all(16),
              children: [Text(p[1])],
            );
          }).toList(),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext c) {
    final s = service.settings;
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<ThemeMode>(
            initialValue: s.themeMode,
            decoration: const InputDecoration(
              labelText: 'Theme',
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(value: ThemeMode.system, child: Text('System')),
              DropdownMenuItem(value: ThemeMode.light, child: Text('Light')),
              DropdownMenuItem(value: ThemeMode.dark, child: Text('Dark')),
            ],
            onChanged: (v) {
              if (v != null) service.updateSettings(s.copyWith(themeMode: v));
            },
          ),
          ListTile(
            title: const Text('Default focus duration'),
            subtitle: Text('${s.focusMinutes} minutes'),
            trailing: Wrap(
              children: [
                IconButton(
                  onPressed: s.focusMinutes > 5
                      ? () => service.updateSettings(
                          s.copyWith(focusMinutes: s.focusMinutes - 5),
                        )
                      : null,
                  icon: const Icon(Icons.remove),
                ),
                IconButton(
                  onPressed: s.focusMinutes < 120
                      ? () => service.updateSettings(
                          s.copyWith(focusMinutes: s.focusMinutes + 5),
                        )
                      : null,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
          ),
          ListTile(
            title: const Text('Privacy Policy'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => legal(c, 'Privacy Policy', const [
              'Overview|Focusio works offline and stores study information locally.',
              'Data stored|Subjects, tasks, focus sessions, timer settings, and preferences may be stored on your device.',
              'Accounts|No account is required for the core experience.',
              'Sharing|Focusio does not sell or rent personal information.',
              'Deletion|You can delete all local data from Settings.',
              'Security|No storage method is guaranteed to be completely secure.',
              'Changes|This policy may change as the app evolves.',
            ]),
          ),
          ListTile(
            title: const Text('Terms and Conditions'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => legal(c, 'Terms and Conditions', const [
              'Acceptance|Using Focusio means you accept these terms.',
              'Purpose|Focusio is a productivity and study-planning tool.',
              'Responsibility|You are responsible for how you use study plans and timers.',
              'No guarantee|The app does not guarantee academic results.',
              'Availability|Features may be changed or removed.',
              'Liability|The app is provided as available to the extent permitted by law.',
            ]),
          ),
          ListTile(
            title: Text(
              'Clear all data',
              style: TextStyle(color: Theme.of(c).colorScheme.error),
            ),
            leading: Icon(
              Icons.delete_forever,
              color: Theme.of(c).colorScheme.error,
            ),
            onTap: () async {
              final ok =
                  await showDialog<bool>(
                    context: c,
                    builder: (_) => AlertDialog(
                      title: const Text('Clear all data?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(c, false),
                          child: const Text('Cancel'),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.pop(c, true),
                          child: const Text('Clear'),
                        ),
                      ],
                    ),
                  ) ??
                  false;
              if (ok) await service.clearAll();
            },
          ),
        ],
      ),
    );
  }
}
