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
  final _pager = PageController();

  /// How many times each tab has been brought to the front (replays count-ups).
  final _visits = [0, 0, 0, 0];

  /// Set while a drill is running, so a stray sideways swipe can't leave it.
  final swipeLocked = ValueNotifier(false);

  void go(int i, {String? cat}) {
    if (cat != null) setState(() => libraryCat = cat);
    if (i == index) return;
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _pager.jumpToPage(i);
    } else {
      _pager.animateToPage(i, duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic);
    }
  }

  @override
  void dispose() {
    _pager.dispose();
    swipeLocked.dispose();
    super.dispose();
  }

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
      // Swipe sideways between tabs, or tap them below. Every tab stays alive
      // (a running drill, a search) while it is off screen.
      body: ValueListenableBuilder(
        valueListenable: swipeLocked,
        builder: (context, locked, _) => PageView(
          controller: _pager,
          physics: locked ? const NeverScrollableScrollPhysics() : null,
          onPageChanged: (i) => setState(() {
            index = i;
            _visits[i]++;
          }),
          children: [
            for (var i = 0; i < pages.length; i++)
              _KeepAlive(
                child: TabVisit(visit: _visits[i], child: pages[i]),
              ),
          ],
        ),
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

/// Keeps a tab's state while it is scrolled off screen in the PageView.
class _KeepAlive extends StatefulWidget {
  const _KeepAlive({required this.child});
  final Widget child;

  @override
  State<_KeepAlive> createState() => _KeepAliveState();
}

class _KeepAliveState extends State<_KeepAlive> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
