import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../state/progress_store.dart';
import '../theme/brutal.dart';
import '../widgets/brutal.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pc = PageController();
  int _page = 0;

  static const _pages = [
    (
      color: Palette.yellow,
      title: 'Learn a trick',
      body:
          '102 shortcuts for multiplying, dividing, squaring, roots and percentages. Each one comes with a short rule and a worked example.',
    ),
    (
      color: Palette.blue,
      title: 'Practise it',
      body: 'Fresh problems every time. Stuck? Tap “Show how” for every step. Get five in a row to master a trick.',
    ),
    (
      color: Palette.pink,
      title: 'Beat the clock',
      body: 'Speed drills for +, −, × and ÷ at three levels. No ads, no account, and it all works offline.',
    ),
  ];

  void _next() {
    if (_page < _pages.length - 1) {
      _pc.nextPage(duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic);
    } else {
      Progress.read(context).finishOnboarding();
    }
  }

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.bc;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 12, 0),
              child: Row(
                children: [
                  const _Logo(),
                  const SizedBox(width: 10),
                  Text('Math Tricks', style: Txt.h2.copyWith(color: c.text)),
                  const Spacer(),
                  TextButton(
                    onPressed: () => Progress.read(context).finishOnboarding(),
                    child: Text(
                      'Skip',
                      style: Txt.body.copyWith(color: c.muted, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pc,
                itemCount: _pages.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (context, i) {
                  final p = _pages[i];
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // The illustration takes the height the text doesn't need (up to a
                        // cap), scaled as one piece so it fits short and tall phones alike.
                        Flexible(
                          child:
                              ConstrainedBox(
                                    constraints: const BoxConstraints(maxWidth: 440, maxHeight: 440),
                                    child: FittedBox(
                                      child: SizedBox.square(
                                        dimension: 340,
                                        child: _Art(index: i, color: p.color),
                                      ),
                                    ),
                                  )
                                  .animate(key: ValueKey('art$i'))
                                  .fadeIn(duration: 300.ms)
                                  .scaleXY(begin: 0.92, end: 1, curve: Curves.easeOutBack, duration: 450.ms),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          p.title,
                          style: Txt.display.copyWith(color: c.text),
                          textAlign: TextAlign.center,
                        ).animate(key: ValueKey('t$i')).fadeIn(delay: 120.ms).slideY(begin: 0.2, end: 0),
                        const SizedBox(height: 12),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 520),
                          child: Text(
                            p.body,
                            style: Txt.body.copyWith(color: c.muted),
                            textAlign: TextAlign.center,
                          ),
                        ).animate(key: ValueKey('b$i')).fadeIn(delay: 220.ms),
                        const SizedBox(height: 8),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
              child: Row(
                children: [
                  for (var i = 0; i < _pages.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: i == _page ? 28 : 12,
                      height: 12,
                      margin: const EdgeInsets.only(right: 6),
                      decoration: BoxDecoration(
                        color: i == _page ? Palette.ink : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: c.border, width: 2),
                      ),
                    ),
                  const Spacer(),
                  BrutalButton(
                    _page == _pages.length - 1 ? 'Get started' : 'Next',
                    icon: Icons.arrow_forward_rounded,
                    onTap: _next,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) => Container(
    width: 34,
    height: 34,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: Palette.yellow,
      borderRadius: BorderRadius.circular(6),
      border: Border.all(color: context.bc.border, width: 2.5),
      boxShadow: [BoxShadow(color: context.bc.shadow, offset: const Offset(2, 2))],
    ),
    child: Text('÷×', style: Txt.mono(14, w: 800).copyWith(color: Palette.ink)),
  );
}

/// The app mark, reused in headers.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key});
  @override
  Widget build(BuildContext context) => const _Logo();
}

/// One onboarding illustration, drawn on a 340 × 340 canvas: a sticker-stack of
/// two cards plus a couple of loose stickers, showing what that step is about.
class _Art extends StatelessWidget {
  const _Art({required this.index, required this.color});
  final int index;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final back = [Palette.pink, Palette.yellow, Palette.violet][index];
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: 34,
          top: 22,
          right: 8,
          bottom: 58,
          child: Transform.rotate(
            angle: 0.07,
            child: BrutalBox(color: back, child: const SizedBox.expand()),
          ),
        ),
        Positioned(
          left: 8,
          top: 52,
          right: 26,
          bottom: 26,
          child: Transform.rotate(
            angle: -0.035,
            child: BrutalBox(
              color: color,
              shadow: B.shadowBig,
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
              // Shrinks rather than overflows with large system text sizes.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: switch (index) {
                  0 => const _TrickArt(),
                  1 => const _StepsArt(),
                  _ => const _ClockArt(),
                },
              ),
            ),
          ),
        ),
        ...switch (index) {
          0 => [
            _sticker(left: 0, top: 6, angle: -0.18, color: Palette.white, child: _stickerText('×11')),
            _sticker(right: 0, bottom: 0, angle: 0.14, color: Palette.violet, child: _stickerText('√')),
          ],
          1 => [
            _sticker(
              right: 4,
              top: 0,
              angle: 0.16,
              color: Palette.green,
              child: const Icon(Icons.check_rounded, color: Palette.ink, size: 30),
            ),
          ],
          _ => [
            _sticker(left: 0, top: 4, angle: -0.14, color: Palette.yellow, child: _stickerText('BEST 23')),
            _sticker(
              right: 2,
              bottom: 2,
              angle: 0.12,
              color: Palette.white,
              child: const Icon(Icons.local_fire_department_rounded, color: Palette.pink, size: 30),
            ),
          ],
        },
      ],
    );
  }

  static Widget _stickerText(String t) => Text(t, style: Txt.mono(20, w: 800).copyWith(color: Palette.ink));

  static Widget _sticker({
    double? left,
    double? top,
    double? right,
    double? bottom,
    required double angle,
    required Color color,
    required Widget child,
  }) => Positioned(
    left: left,
    top: top,
    right: right,
    bottom: bottom,
    child: Transform.rotate(
      angle: angle,
      child: BrutalBox(color: color, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), child: child),
    ),
  );
}

class _TrickArt extends StatelessWidget {
  const _TrickArt();

  @override
  Widget build(BuildContext context) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Text('47 × 11', style: Txt.mono(46, w: 800).copyWith(color: Palette.ink)),
      const SizedBox(height: 18),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (final (d, hot) in [('4', false), ('4+7', true), ('7', false)])
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: hot ? Palette.pink : Palette.white,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: Palette.ink, width: 2.5),
              ),
              child: Text(d, style: Txt.mono(20, w: 800).copyWith(color: Palette.ink)),
            ),
        ],
      ),
      const SizedBox(height: 14),
      Text('= 517', style: Txt.mono(26, w: 700).copyWith(color: Palette.ink)),
    ],
  );
}

class _StepsArt extends StatelessWidget {
  const _StepsArt();

  @override
  Widget build(BuildContext context) {
    const steps = ['Split 47 → 4 _ 7', 'Add 4 + 7 = 11', 'Carry the 1', '= 517'];
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, t) in steps.indexed)
          Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: i == steps.length - 1 ? Palette.green : Palette.yellow,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: Palette.ink, width: 2.5),
                      ),
                      child: Text('${i + 1}', style: Txt.mono(15, w: 800).copyWith(color: Palette.ink)),
                    ),
                    const SizedBox(width: 12),
                    Text(t, style: Txt.mono(18, w: 700).copyWith(color: Palette.ink)),
                  ],
                ),
              )
              .animate(key: ValueKey('step$i'))
              .fadeIn(delay: (250 + 220 * i).ms, duration: 250.ms)
              .slideX(begin: -0.15, end: 0),
      ],
    );
  }
}

class _ClockArt extends StatelessWidget {
  const _ClockArt();

  @override
  Widget build(BuildContext context) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Text('60 s', style: Txt.mono(64, w: 800).copyWith(color: Palette.ink)),
      const SizedBox(height: 14),
      TweenAnimationBuilder<double>(
        tween: Tween(begin: 1, end: 0.35),
        duration: const Duration(milliseconds: 2400),
        curve: Curves.easeInOut,
        builder: (_, v, _) => SizedBox(
          width: 220,
          child: BrutalBar(value: v, color: Palette.yellow, height: 20),
        ),
      ),
      const SizedBox(height: 14),
      Text('23 correct', style: Txt.mono(22, w: 700).copyWith(color: Palette.ink)),
    ],
  );
}
