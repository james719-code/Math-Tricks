import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../engine/tricks.dart';
import '../state/progress_store.dart';
import '../theme/brutal.dart';
import '../widgets/brutal.dart';
import 'onboarding_screen.dart';
import 'settings_screen.dart';
import 'shell.dart';
import 'trick_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 5) return 'Up late?';
    if (h < 12) return 'Good morning';
    if (h < 18) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final s = Progress.of(context);
    final c = context.bc;
    final last = trickById(s.lastTrick);
    final tod = trickOfTheDay();
    final acc = s.todayAttempts == 0 ? '–' : '${(100 * s.todayCorrect / s.todayAttempts).round()}%';
    final wide = MediaQuery.sizeOf(context).width >= 700;

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
            sliver: SliverList.list(
              children: [
                Row(
                  children: [
                    const AppLogo(),
                    const SizedBox(width: 10),
                    Text('Math Tricks', style: Txt.h2.copyWith(color: c.text)),
                    const Spacer(),
                    Pressable(
                      onTap: () =>
                          Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingsScreen())),
                      padding: const EdgeInsets.all(8),
                      shadow: const Offset(2, 2),
                      semanticLabel: 'Settings',
                      child: Icon(Icons.settings_rounded, color: c.text, size: 22),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                Text(_greeting(), style: Txt.body.copyWith(color: c.muted)),
                Text(
                  s.practisedToday ? 'Nice work today.' : 'Ready for a quick round?',
                  style: Txt.display.copyWith(color: c.text),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: StatTile(
                        value: '${s.currentStreak}',
                        label: 'day streak',
                        color: Palette.pink,
                        icon: Icons.local_fire_department_rounded,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatTile(value: '${s.todayCorrect}', label: 'today', icon: Icons.check_rounded),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatTile(value: acc, label: 'accuracy'),
                    ),
                  ],
                ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.1, end: 0),
                SectionLabel(s.stats.isEmpty ? 'Start here' : 'Pick up where you left off'),
                _TrickCard(trick: last, tag: s.stats.isEmpty ? 'START' : 'CONTINUE', big: true),
                const SectionLabel('Trick of the day'),
                _TrickCard(trick: tod, tag: 'TODAY'),
                SectionLabel(
                  'Categories',
                  trailing: Text('${tricks.length} tricks', style: Txt.small.copyWith(color: c.muted)),
                ),
                GridView.count(
                  crossAxisCount: wide ? 3 : 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  childAspectRatio: 1.35,
                  children: [
                    for (var i = 0; i < categories.length; i++)
                      _CategoryTile(
                        cat: categories[i],
                      ).animate(delay: (60 * i).ms).fadeIn(duration: 260.ms).slideY(begin: 0.15, end: 0),
                  ],
                ),
                const SizedBox(height: 18),
                BrutalButton(
                  'Start a 60-second speed drill',
                  icon: Icons.bolt_rounded,
                  color: Palette.green,
                  expand: true,
                  onTap: () => Shell.of(context)?.go(2),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TrickCard extends StatelessWidget {
  const _TrickCard({required this.trick, required this.tag, this.big = false});
  final Trick trick;
  final String tag;
  final bool big;

  @override
  Widget build(BuildContext context) {
    final s = Progress.of(context).stat(trick.id);
    final color = Palette.forCat(trick.cat);
    return TrickOpener(
      trick: trick,
      builder: (context, open) => Pressable(
        onTap: open,
        color: big ? color : null,
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CategoryBadge(trick.cat, short: true),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          tag,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Txt.label.copyWith(color: big ? Palette.ink : context.bc.muted),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(trick.name, style: Txt.h2.copyWith(color: big ? Palette.ink : context.bc.text)),
                  const SizedBox(height: 4),
                  Text(
                    trick.rule,
                    style: Txt.small.copyWith(color: big ? Palette.ink : context.bc.muted),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              children: [
                MasteryDots(s.level, color: big ? Palette.ink : Palette.green, onFill: big),
                const SizedBox(height: 14),
                Icon(Icons.arrow_forward_rounded, color: big ? Palette.ink : context.bc.text),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.cat});
  final String cat;

  @override
  Widget build(BuildContext context) {
    final s = Progress.of(context);
    final total = tricksIn(cat).length;
    final done = s.catMastered(cat);
    return Pressable(
      onTap: () => Shell.of(context)?.go(1, cat: cat),
      color: Palette.forCat(cat),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(catGlyph[cat]!, style: Txt.mono(28, w: 800).copyWith(color: Palette.ink)),
          const Spacer(),
          Text(
            cat,
            style: Txt.h3.copyWith(color: Palette.ink),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text('$done / $total mastered', style: Txt.small.copyWith(color: Palette.ink)),
        ],
      ),
    );
  }
}
