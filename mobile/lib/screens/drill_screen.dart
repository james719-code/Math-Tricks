import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:share_plus/share_plus.dart';

import '../engine/drill.dart';
import '../engine/util.dart';
import '../state/progress_store.dart';
import '../theme/brutal.dart';
import '../widgets/brutal.dart';
import '../widgets/confetti.dart';
import '../widgets/practice.dart';
import 'shell.dart';

enum _Phase { setup, run, end }

class _Miss {
  const _Miss(this.q, this.ans, this.typed);
  final String q;
  final int ans;
  final String typed;
}

class DrillScreen extends StatefulWidget {
  const DrillScreen({super.key});

  @override
  State<DrillScreen> createState() => _DrillScreenState();
}

class _DrillScreenState extends State<DrillScreen> with SingleTickerProviderStateMixin {
  _Phase _phase = _Phase.setup;
  int _score = 0, _shake = 0, _countdown = 0;
  final List<_Miss> _misses = [];
  DrillProblem? _p;
  String _input = '';
  AnswerState _state = AnswerState.idle;
  String _fb = '';
  Timer? _tick; // 3-2-1 countdown

  /// Runs from 0 to 1 over the drill. Driving the timer bar from this (instead
  /// of a periodic setState) keeps it smooth and repaints only the bar.
  late final AnimationController _clock;

  @override
  void initState() {
    super.initState();
    _clock = AnimationController(vsync: this)
      ..addStatusListener((st) {
        if (st == AnimationStatus.completed && _phase == _Phase.run) _finish();
      });
  }

  bool _newBest = false;
  int? _prevBest;

  /// Seconds actually played when the run was ended with End; null for a full run.
  int? _earlySecs;

  @override
  void dispose() {
    _tick?.cancel();
    _clock.dispose();
    _shell?.swipeLocked.value = false;
    super.dispose();
  }

  ShellState? _shell;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _shell = Shell.of(context);
  }

  void _start() {
    _shell?.swipeLocked.value = true;
    final s = Progress.read(context);
    _prevBest = s.currentDrillBest;
    setState(() {
      _phase = _Phase.run;
      _score = 0;
      _misses.clear();
      _countdown = 3;
      _fb = '';
      _earlySecs = null;
    });
    _clock
      ..stop()
      ..value = 0;
    _tick?.cancel();
    _tick = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      if (_countdown > 1) {
        setState(() => _countdown--);
      } else {
        t.cancel();
        setState(() => _countdown = 0);
        _go();
      }
    });
  }

  void _go() {
    final s = Progress.read(context);
    _next();
    _clock
      ..duration = Duration(seconds: s.drillTime)
      ..forward(from: 0);
  }

  void _next() {
    final s = Progress.read(context);
    setState(() {
      _p = drillProblem(pick(s.drillOpsSel.toList()), s.drillLevel);
      _input = '';
      _state = AnswerState.idle;
    });
  }

  void _finish({bool early = false}) {
    _shell?.swipeLocked.value = false;
    _tick?.cancel();
    _clock.stop();
    final s = Progress.read(context);
    if (early) {
      // A cut-short run isn't comparable with full runs, so it never sets a best.
      final played = _countdown > 0 ? 0 : (_clock.value * s.drillTime).floor();
      setState(() {
        _phase = _Phase.end;
        _newBest = false;
        _earlySecs = played.clamp(0, s.drillTime);
      });
      return;
    }
    final best = s.finishDrill(_score);
    if (best && _score > 0) s.good();
    setState(() {
      _phase = _Phase.end;
      _newBest = best && _score > 0;
    });
    if (_newBest) WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? celebrate(context) : null);
  }

  void _onKey(String k) {
    if (_phase != _Phase.run || _countdown > 0 || _p == null) return;
    final s = Progress.read(context);
    if (k == 'ok') {
      if (_input.isEmpty || _input == '.') return;
      final ok = sameAnswer(double.parse(_input), _p!.ans);
      s.recordDrillAnswer(ok);
      if (ok) {
        _score++;
        setState(() {
          _fb = '';
          _state = AnswerState.right;
          _shake++;
        });
      } else {
        s.bad();
        _misses.add(_Miss(_p!.q, _p!.ans, _input));
        setState(() {
          _fb = '${_p!.q} = ${_p!.ans}';
          _state = AnswerState.wrong;
          _shake++;
        });
      }
      Future.delayed(Duration(milliseconds: ok ? 140 : 650), () {
        if (mounted && _phase == _Phase.run) _next();
      });
      return;
    }
    if (_state != AnswerState.idle) return;
    setState(() => _input = applyKey(_input, k));
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: switch (_phase) {
          _Phase.setup => _setup(context),
          _Phase.run => _run(context),
          _Phase.end => _endView(context),
        },
      ),
    );
  }

  /// Settings label in the fixed operator order, e.g. "+ − × ÷ · Medium · 60 s".
  static String _label(Set<String> ops, String level, int time) =>
      '${drillOps.where(ops.contains).join(' ')} · $level · $time s';

  /// A bar pinned above the bottom nav, so the main action is always in reach.
  Widget _actionBar(BuildContext context, List<Widget> children) {
    final c = context.bc;
    return Container(
      decoration: BoxDecoration(
        color: c.bg,
        border: Border(
          top: BorderSide(color: c.border, width: B.border),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(mainAxisSize: MainAxisSize.min, children: children),
        ),
      ),
    );
  }

  Widget _setup(BuildContext context) {
    final s = Progress.of(context);
    final c = context.bc;
    final best = s.currentDrillBest;
    final top = s.drillBest.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final topScore = top.isEmpty ? null : top.first.value;

    return Column(
      key: const ValueKey('setup'),
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            children: [
              Text('Speed drill', style: Txt.display.copyWith(color: c.text)),
              const SizedBox(height: 6),
              Text(
                'Answer as many as you can before time runs out. A wrong answer shows the right one and moves on.',
                style: Txt.body.copyWith(color: c.muted),
              ),
              const SizedBox(height: 20),
              BrutalBox(
                color: Palette.yellow,
                shadow: B.shadowBig,
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('YOUR BEST', style: Txt.label.copyWith(color: Palette.ink)),
                          CountUpText(
                            best?.toString() ?? '–',
                            style: Txt.mono(56, w: 800).copyWith(color: Palette.ink, height: 1.1),
                          ),
                          Text(
                            best == null ? 'No score yet with these settings' : 'correct with these settings',
                            style: Txt.small.copyWith(color: Palette.ink, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                    Transform.rotate(
                      angle: 0.08,
                      child: BrutalBox(
                        color: Palette.white,
                        padding: const EdgeInsets.all(12),
                        child: const Icon(Icons.emoji_events_rounded, color: Palette.ink, size: 40),
                      ),
                    ),
                  ],
                ),
              ),
              const SectionLabel('Operations'),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final op in drillOps)
                    BrutalChip(
                      '  $op  ',
                      selected: s.drillOpsSel.contains(op),
                      color: Palette.blue,
                      onTap: () {
                        final set = {...s.drillOpsSel};
                        if (set.contains(op)) {
                          if (set.length > 1) set.remove(op);
                        } else {
                          set.add(op);
                        }
                        s.setDrill(ops: set);
                      },
                    ),
                ],
              ),
              const SectionLabel('Level'),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final l in drillLevels)
                    BrutalChip(
                      l,
                      selected: s.drillLevel == l,
                      color: Palette.violet,
                      onTap: () => s.setDrill(level: l),
                    ),
                ],
              ),
              const SectionLabel('Time'),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final t in drillTimes)
                    BrutalChip(
                      '$t s',
                      selected: s.drillTime == t,
                      color: Palette.mint,
                      onTap: () => s.setDrill(time: t),
                    ),
                ],
              ),
              const SectionLabel('Your drills'),
              Row(
                children: [
                  Expanded(
                    child: StatTile(value: '${s.drillGames}', label: 'played'),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatTile(value: topScore?.toString() ?? '–', label: 'top score'),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatTile(value: '${s.drillBest.length}', label: 'setups tried'),
                  ),
                ],
              ),
              if (top.isEmpty) ...[
                const SizedBox(height: 16),
                BrutalBox(
                  color: Palette.blue,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.lightbulb_outline_rounded, color: Palette.ink),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'New to drills? Warm up on Easy with + and −, then add × and ÷ once you clear 20.',
                          style: Txt.body.copyWith(color: Palette.ink),
                        ),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                SectionLabel(
                  'Top scores',
                  trailing: Text('tap to load', style: Txt.small.copyWith(color: c.muted)),
                ),
                BrutalBox(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [for (final (i, e) in top.take(5).indexed) _topRow(context, i, e.key, e.value)],
                  ),
                ),
              ],
            ],
          ),
        ),
        _actionBar(context, [
          BrutalButton('Start', icon: Icons.play_arrow_rounded, color: Palette.green, expand: true, onTap: _start),
        ]),
      ],
    );
  }

  Widget _topRow(BuildContext context, int i, String key, int score) {
    final c = context.bc;
    final s = Progress.read(context);
    final parts = key.split('|');
    final ops = parts[0].split('').toSet();
    final level = parts[1];
    final time = int.parse(parts[2]);
    final current = key == drillKey(s.drillOpsSel, s.drillLevel, s.drillTime);
    return InkWell(
      onTap: () => s.setDrill(ops: ops, level: level, time: time),
      child: Container(
        decoration: BoxDecoration(
          color: current ? Palette.yellow.withValues(alpha: 0.35) : null,
          border: i == 0 ? null : Border(top: BorderSide(color: c.border, width: 2)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Text('${i + 1}', style: Txt.mono(15, w: 700).copyWith(color: c.muted)),
            const SizedBox(width: 14),
            Expanded(
              child: Text(_label(ops, level, time), style: Txt.body.copyWith(color: c.text)),
            ),
            Text('$score', style: Txt.mono(20, w: 800).copyWith(color: c.text)),
          ],
        ),
      ),
    );
  }

  Widget _run(BuildContext context) {
    final c = context.bc;
    final s = Progress.of(context);
    // Seconds left and the warning colour, read from the clock on each frame.
    int secsLeft() => ((1 - _clock.value) * s.drillTime).ceil();
    bool low() => _countdown == 0 && secsLeft() <= 5;
    return KeypadShortcuts(
      key: const ValueKey('run'),
      onKey: _onKey,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            child: Column(
              children: [
                RepaintBoundary(
                  child: AnimatedBuilder(
                    animation: _clock,
                    builder: (_, _) => BrutalBar(
                      value: _countdown > 0 ? 1 : 1 - _clock.value,
                      color: low() ? Palette.pink : Palette.yellow,
                      height: 18,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    AnimatedBuilder(
                      animation: _clock,
                      builder: (_, _) => Text(
                        _countdown > 0 ? 'Get ready' : '${secsLeft()} s left',
                        style: Txt.mono(16, w: 700).copyWith(color: low() ? Palette.pink : c.text),
                      ),
                    ),
                    const Spacer(),
                    Text('$_score correct', style: Txt.mono(16, w: 700).copyWith(color: c.text)),
                    const SizedBox(width: 12),
                    BrutalButton('End', dense: true, color: null, onTap: () => _finish(early: true)),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: Center(
              child: _countdown > 0
                  ? Text('$_countdown', style: Txt.mono(110, w: 800).copyWith(color: c.text))
                        .animate(key: ValueKey('cd$_countdown'))
                        .scaleXY(begin: 1.6, end: 1, duration: 350.ms, curve: Curves.easeOutBack)
                        .fadeIn(duration: 150.ms)
                  : SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(s.drillLevel.toUpperCase(), style: Txt.label.copyWith(color: c.muted)),
                          const SizedBox(height: 6),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(_p?.q ?? '', style: Txt.mono(48, w: 800).copyWith(color: c.text))
                                .animate(key: ValueKey('${_p?.q}$_score${_misses.length}'))
                                .fadeIn(duration: 120.ms)
                                .slideY(begin: -0.25, end: 0, duration: 160.ms),
                          ),
                          const SizedBox(height: 16),
                          AnswerBox(text: _input, state: _state, shakeKey: _shake),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 22,
                            child: Text(
                              _state == AnswerState.wrong ? _fb : '',
                              style: Txt.mono(16, w: 700).copyWith(color: c.text),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: c.bg,
              border: Border(
                top: BorderSide(color: c.border, width: B.border),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(10, 8, 12, 8),
            child: Center(
              child: Keypad(onKey: _onKey, okLabel: 'Enter'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _endView(BuildContext context) {
    final c = context.bc;
    final s = Progress.of(context);
    final ops = drillOps.where(s.drillOpsSel.contains).join(' ');
    final early = _earlySecs != null;
    final secs = _earlySecs ?? s.drillTime;
    final answered = _score + _misses.length;
    final acc = answered == 0 ? '–' : '${(100 * _score / answered).round()}%';
    final pace = answered == 0 ? '–' : '${(secs / answered).toStringAsFixed(1)}s';
    final ink = _newBest ? Palette.ink : c.text;

    return Column(
      key: const ValueKey('end'),
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            children: [
              Text(early ? 'ENDED EARLY' : "TIME'S UP", style: Txt.label.copyWith(color: c.muted)),
              const SizedBox(height: 10),
              BrutalBox(
                color: _newBest ? Palette.yellow : c.surface,
                shadow: B.shadowBig,
                padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 16),
                child: Column(
                  children: [
                    if (_newBest)
                      Transform.rotate(
                        angle: -0.05,
                        child: BrutalBox(
                          color: Palette.pink,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          child: Text('NEW BEST', style: Txt.label.copyWith(color: Palette.ink)),
                        ),
                      ).animate().scaleXY(begin: 0, end: 1, delay: 300.ms, curve: Curves.easeOutBack),
                    CountUpText(
                      '$_score',
                      duration: const Duration(milliseconds: 900),
                      style: Txt.mono(84, w: 800).copyWith(color: ink),
                    ).animate().scaleXY(begin: 0.4, end: 1, duration: 500.ms, curve: Curves.elasticOut),
                    Text('correct in $secs s', style: Txt.h3.copyWith(color: ink)),
                    const SizedBox(height: 10),
                    Text(
                      early
                          ? "Ended early, so it doesn't count toward your best."
                          : _newBest
                          ? (_prevBest == null ? 'First score with these settings.' : 'Up from $_prevBest.')
                          : 'Best with these settings: ${s.currentDrillBest ?? 0}.',
                      style: Txt.body.copyWith(color: _newBest ? Palette.ink : c.muted),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text('$ops · ${s.drillLevel}', style: Txt.small.copyWith(color: _newBest ? Palette.ink : c.muted)),
                  ],
                ),
              ),
              const SectionLabel('This run'),
              Row(
                children: [
                  Expanded(
                    child: StatTile(value: '$answered', label: 'answered'),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatTile(value: acc, label: 'accuracy'),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatTile(value: pace, label: 'per answer'),
                  ),
                ],
              ),
              if (_misses.isNotEmpty) ...[
                SectionLabel('Missed (${_misses.length})'),
                BrutalBox(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Column(
                    children: [
                      for (final m in _misses.take(15))
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text('${m.q} = ${m.ans}', style: Txt.mono(16, w: 700).copyWith(color: c.text)),
                              ),
                              Text(
                                m.typed,
                                style: Txt.mono(15).copyWith(color: c.muted, decoration: TextDecoration.lineThrough),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ] else if (answered > 0) ...[
                const SizedBox(height: 16),
                BrutalBox(
                  color: Palette.green,
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle_outline_rounded, color: Palette.ink),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Clean run: no misses. Try a harder level or add another operation.',
                          style: Txt.body.copyWith(color: Palette.ink),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        _actionBar(context, [
          BrutalButton('Go again', icon: Icons.replay_rounded, color: Palette.green, expand: true, onTap: _start),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: BrutalButton(
                  'Settings',
                  icon: Icons.tune_rounded,
                  color: null,
                  expand: true,
                  onTap: () => setState(() => _phase = _Phase.setup),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: BrutalButton(
                  'Share',
                  icon: Icons.ios_share_rounded,
                  color: Palette.pink,
                  expand: true,
                  onTap: () => SharePlus.instance.share(
                    ShareParams(
                      text: 'I got $_score right in $secs s on Math Tricks ($ops, ${s.drillLevel}). Can you beat it?',
                    ),
                  ),
                ),
              ),
            ],
          ),
        ]),
      ],
    );
  }
}
