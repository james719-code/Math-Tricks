import 'package:flutter/material.dart';

import '../engine/tricks.dart';
import '../state/progress_store.dart';
import '../theme/brutal.dart';
import '../widgets/brutal.dart';

// Release builds pass --dart-define=APP_VERSION=x.y.z (see .github/workflows/release.yml).
const appVersion = String.fromEnvironment('APP_VERSION', defaultValue: '1.0.0');

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _confirmReset(BuildContext context) async {
    final s = Progress.read(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset all progress?'),
        content: const Text(
          'This deletes your stats, streak and drill best scores on this phone. It cannot be undone.',
        ),
        actions: [
          BrutalButton('Cancel', color: null, dense: true, onTap: () => Navigator.pop(ctx, false)),
          BrutalButton('Reset', color: Palette.pink, dense: true, onTap: () => Navigator.pop(ctx, true)),
        ],
      ),
    );
    if (ok == true) {
      await s.resetProgress();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Progress reset.')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = Progress.of(context);
    final c = context.bc;
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          const SectionLabel('Appearance'),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final (m, label) in [
                (ThemeMode.system, 'System'),
                (ThemeMode.light, 'Light'),
                (ThemeMode.dark, 'Dark'),
              ])
                BrutalChip(label, selected: s.themeMode == m, onTap: () => s.setTheme(m)),
            ],
          ),
          const SectionLabel('Feedback'),
          BrutalBox(
            padding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Vibration', style: Txt.h3.copyWith(color: c.text)),
                      Text('A small buzz on key presses and answers', style: Txt.small.copyWith(color: c.muted)),
                    ],
                  ),
                ),
                Switch(value: s.haptics, onChanged: s.setHaptics),
              ],
            ),
          ),
          const SectionLabel('Your data'),
          BrutalBox(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Everything stays on this phone.', style: Txt.h3.copyWith(color: c.text)),
                const SizedBox(height: 4),
                Text('No ads, no account, no tracking, no internet needed.', style: Txt.small.copyWith(color: c.muted)),
                const SizedBox(height: 14),
                BrutalButton(
                  'Reset progress',
                  icon: Icons.delete_outline_rounded,
                  color: Palette.pink,
                  dense: true,
                  onTap: () => _confirmReset(context),
                ),
              ],
            ),
          ),
          const SectionLabel('About'),
          BrutalBox(
            color: Palette.yellow,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Math Tricks $appVersion', style: Txt.h2.copyWith(color: Palette.ink)),
                const SizedBox(height: 4),
                Text(
                  '${tricks.length} mental math tricks in ${categories.length} categories, plus speed drills.',
                  style: Txt.body.copyWith(color: Palette.ink),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          BrutalButton(
            'Licences',
            icon: Icons.description_outlined,
            color: null,
            dense: true,
            onTap: () =>
                showLicensePage(context: context, applicationName: 'Math Tricks', applicationVersion: appVersion),
          ),
          const SizedBox(height: 14),
          BrutalButton(
            'Show the intro again',
            icon: Icons.school_outlined,
            color: null,
            dense: true,
            onTap: () {
              Navigator.of(context).popUntil((r) => r.isFirst);
              s.replayOnboarding();
            },
          ),
        ],
      ),
    );
  }
}
