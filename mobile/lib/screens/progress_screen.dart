import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../engine/tricks.dart';
import '../state/progress_store.dart';
import '../theme/brutal.dart';
import '../widgets/brutal.dart';
import 'trick_screen.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Progress.of(context);
    final c = context.bc;
    final acc = s.totalAttempts == 0 ? '–' : '${(100 * s.totalCorrect / s.totalAttempts).round()}%';
    final weakest = s.weakest;
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: [
          Text('Progress', style: Txt.display.copyWith(color: c.text)),
          const SizedBox(height: 6),
          Text('Saved on this phone only. Nothing leaves your device.', style: Txt.small.copyWith(color: c.muted)),
          const SizedBox(height: 18),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 2.1,
            children: [
              StatTile(value: '${s.masteredCount}/${tricks.length}', label: 'tricks mastered', color: Palette.green),
              StatTile(
                value: '${s.currentStreak}',
                label: 'day streak',
                color: Palette.pink,
                icon: Icons.local_fire_department_rounded,
              ),
              StatTile(value: '${s.totalCorrect}', label: 'problems solved'),
              StatTile(value: acc, label: 'accuracy'),
              StatTile(value: '${s.triedCount}', label: 'tricks tried'),
              StatTile(value: '${s.drillGames}', label: 'drills played'),
            ],
          ).animate().fadeIn(duration: 300.ms),
          const SectionLabel('By category'),
          BrutalBox(
            child: Column(
              children: [
                for (final cat in categories)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text('${catGlyph[cat]}  $cat', style: Txt.h3.copyWith(color: c.text)),
                            const Spacer(),
                            Text(
                              '${s.catMastered(cat)}/${tricksIn(cat).length}',
                              style: Txt.mono(14, w: 700).copyWith(color: c.text),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        BrutalBar(value: s.catMastered(cat) / tricksIn(cat).length, color: Palette.forCat(cat)),
                        const SizedBox(height: 4),
                        Text(
                          s.catAccuracy(cat) == 0
                              ? 'Not practised yet'
                              : '${(100 * s.catAccuracy(cat)).round()}% accuracy',
                          style: Txt.small.copyWith(color: c.muted),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SectionLabel('Needs work'),
          if (weakest.isEmpty)
            BrutalBox(
              child: Text(
                s.totalAttempts == 0
                    ? 'Practise a few tricks and the ones that trip you up will show here.'
                    : 'Nothing below 90% accuracy. Nice.',
                style: Txt.body.copyWith(color: c.muted),
              ),
            )
          else
            for (final t in weakest)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Pressable(
                  onTap: () => openTrick(context, t),
                  shadow: const Offset(3, 3),
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      CategoryBadge(t.cat, short: true),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(t.name, style: Txt.h3.copyWith(color: c.text)),
                      ),
                      Text(
                        '${(100 * s.stat(t.id).accuracy).round()}%',
                        style: Txt.mono(16, w: 800).copyWith(color: c.text),
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
