import 'package:animations/animations.dart';
import 'package:flutter/material.dart';

import '../theme/brutal.dart';
import '../widgets/brutal.dart';
import 'drill_screen.dart';
import 'home_screen.dart';
import 'library_screen.dart';
import 'progress_screen.dart';

/// Holds the four main tabs behind a brutal bottom bar.
class Shell extends StatefulWidget {
  const Shell({super.key});

  static ShellState? of(BuildContext context) => context.findAncestorStateOfType<ShellState>();

  @override
  State<Shell> createState() => ShellState();
}

class ShellState extends State<Shell> {
  int index = 0;
  String? libraryCat;

  void go(int i, {String? cat}) => setState(() {
    index = i;
    if (cat != null) libraryCat = cat;
  });

  @override
  Widget build(BuildContext context) {
    final c = context.bc;
    final pages = [
      const HomeScreen(),
      LibraryScreen(key: ValueKey(libraryCat), initialCat: libraryCat),
      const DrillScreen(),
      const ProgressScreen(),
    ];
    const items = [
      (Icons.home_rounded, 'Home'),
      (Icons.auto_stories_rounded, 'Tricks'),
      (Icons.timer_rounded, 'Drill'),
      (Icons.insights_rounded, 'Progress'),
    ];
    return Scaffold(
      // IndexedStack keeps every tab alive (a running drill, a search), and
      // each tab fades through as it comes to the front.
      body: IndexedStack(
        index: index,
        children: [for (var i = 0; i < pages.length; i++) _TabFade(active: i == index, child: pages[i])],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: c.surface,
          border: Border(
            top: BorderSide(color: c.border, width: B.border),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
            child: Row(
              children: [
                for (var i = 0; i < items.length; i++)
                  Expanded(
                    child: Semantics(
                      selected: i == index,
                      button: true,
                      label: items[i].$2,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => go(i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          padding: const EdgeInsets.symmetric(vertical: 7),
                          decoration: BoxDecoration(
                            color: i == index ? Palette.yellow : Colors.transparent,
                            borderRadius: BorderRadius.circular(B.radius),
                            border: Border.all(color: i == index ? c.border : Colors.transparent, width: 2.5),
                            boxShadow: i == index ? [BoxShadow(color: c.shadow, offset: const Offset(3, 3))] : null,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(items[i].$1, color: i == index ? Palette.ink : c.text, size: 22),
                              const SizedBox(height: 2),
                              Text(
                                items[i].$2,
                                style: Txt.label.copyWith(
                                  fontSize: 11,
                                  letterSpacing: 0.2,
                                  color: i == index ? Palette.ink : c.text,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Material "fade through" for a tab that stays mounted while hidden.
class _TabFade extends StatefulWidget {
  const _TabFade({required this.active, required this.child});
  final bool active;
  final Widget child;

  @override
  State<_TabFade> createState() => _TabFadeState();
}

class _TabFadeState extends State<_TabFade> with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  int _visit = 0;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 300), value: widget.active ? 1 : 0);
  }

  @override
  void didUpdateWidget(_TabFade old) {
    super.didUpdateWidget(old);
    if (widget.active && !old.active) {
      _visit++;
      if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
        _c.value = 1;
      } else {
        _c.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TabVisit(
    visit: _visit,
    child: FadeThroughTransition(
      animation: _c,
      secondaryAnimation: kAlwaysDismissedAnimation,
      fillColor: Colors.transparent,
      child: widget.child,
    ),
  );
}
