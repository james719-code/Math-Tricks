import 'dart:async';

import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../engine/tricks.dart';
import '../engine/util.dart';
import '../state/progress_store.dart';
import '../theme/brutal.dart';
import '../widgets/brutal.dart';
import '../widgets/confetti.dart';
import '../widgets/practice.dart';

/// Wraps a trick card so tapping it grows the card into the trick screen
/// (Material container transform). [builder] gets the callback to open it.
class TrickOpener extends StatelessWidget {
  const TrickOpener({super.key, required this.trick, required this.builder});
  final Trick trick;
  final Widget Function(BuildContext context, VoidCallback open) builder;

  @override
  Widget build(BuildContext context) {
    final c = context.bc;
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return OpenContainer(
      tappable: false,
      transitionType: ContainerTransitionType.fadeThrough,
      transitionDuration: still ? const Duration(milliseconds: 1) : const Duration(milliseconds: 420),
      closedElevation: 0,
      openElevation: 0,
      closedColor: Colors.transparent,
      middleColor: c.bg,
      openColor: c.bg,
      closedShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(B.radius)),
      openShape: const RoundedRectangleBorder(),
      // Let the card's hard shadow show outside its outline.
      clipBehavior: Clip.none,
      openBuilder: (_, _) => TrickScreen(trick: trick),
      closedBuilder: (context, open) => builder(context, () {
        Progress.read(context).setLastTrick(trick.id);
        open();
      }),
    );
  }
}

void openTrick(BuildContext context, Trick t) {
  Progress.read(context).setLastTrick(t.id);
  Navigator.of(context).push(MaterialPageRoute(builder: (_) => TrickScreen(trick: t)));
}

class TrickScreen extends StatefulWidget {
  const TrickScreen({super.key, required this.trick});
  final Trick trick;

  @override
  State<TrickScreen> createState() => _TrickScreenState();
}

class _TrickScreenState extends State<TrickScreen> {
  late final Trick _trick = widget.trick;
  bool _mix = false;
  late Trick _ptrick = _trick;
  Problem? _prob;
  String _input = '';
  AnswerState _state = AnswerState.idle;
  bool _locked = false, _hinted = false;
  final _watch = Stopwatch();
  int _shake = 0, _tok = 0;
  String _fb = '';
  String _stepsTitle = '';
  List<String> _steps = [];
  Object _stepsKey = 0;
  int _sessionRight = 0;
  Timer? _timer;
  final _stepsAnchor = GlobalKey();

  /// On phones the steps sit below the keypad fold, so bring them into view.
  void _revealSteps() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _stepsAnchor.currentContext;
      if (ctx == null || !ctx.mounted) return;
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
        alignment: 0.05,
      );
    });
  }

  @override
  void initState() {
    super.initState();
    _showExample();
    _newProblem();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _showExample() {
    final ex = _trick.gen();
    _setSteps('Worked example: ${ex.q} = ${fmt(ex.ans)}', ex.steps);
  }

  /// The problem the steps panel is currently explaining, if any.
  Problem? _stepsProb;

  void _setSteps(String title, List<String> steps, {Problem? prob}) {
    _stepsTitle = title;
    _steps = steps;
    _stepsProb = prob;
    _stepsKey = Object();
  }

  void _newProblem() {
    _ptrick = _mix ? pick(tricksIn(_trick.cat)) : _trick;
    Problem p;
    var i = 0;
    do {
      p = _ptrick.gen();
    } while (_prob != null && p.q == _prob!.q && i++ < 6);
    setState(() {
      _prob = p;
      _input = '';
      _state = AnswerState.idle;
      _locked = false;
      _hinted = false;
      _fb = '';
      // The panel still explains the previous problem: say so, so it isn't
      // read as the working for the new one.
      final old = _stepsProb;
      if (old != null) _stepsTitle = 'Last one: ${old.q} = ${fmt(old.ans)}';
    });
    _watch
      ..reset()
      ..start();
  }

  void _submit() {
    final store = Progress.read(context);
    if (_locked) {
      _newProblem();
      return;
    }
    if (_input.isEmpty || _input == '.' || _input == '0.') return;
    final p = _prob!;
    final ok = sameAnswer(double.parse(_input), p.ans);
    final secs = _watch.elapsedMilliseconds / 1000;
    _watch.stop();
    final wasMastered = store.stat(_ptrick.id).level == 3;
    store.recordTrick(_ptrick.id, correct: ok, hinted: _hinted, secs: secs);
    final justMastered = !wasMastered && store.stat(_ptrick.id).level == 3;
    setState(() {
      _shake++;
      _locked = true;
      if (ok) {
        _sessionRight++;
        store.good();
        _state = AnswerState.right;
        _fb = justMastered
            ? 'Mastered! Five in a row.'
            : 'Correct in ${secs.toStringAsFixed(1)} s${_hinted ? ', with the working shown' : ''}';
        if (justMastered) celebrate(context);
        _setSteps('You solved ${p.q} = ${fmt(p.ans)}${_mix ? ' (${_ptrick.name})' : ''}', p.steps, prob: p);
        final my = ++_tok;
        _timer?.cancel();
        _timer = Timer(Duration(milliseconds: justMastered ? 1600 : 750), () {
          if (mounted && my == _tok) _newProblem();
        });
      } else {
        store.bad();
        _state = AnswerState.wrong;
        _fb = 'Not quite. ${p.q} = ${fmt(p.ans)}';
        _setSteps('Working for ${p.q}${_mix ? ' (${_ptrick.name})' : ''}', p.steps, prob: p);
        _revealSteps();
      }
    });
  }

  void _onKey(String k) {
    if (k == 'ok') return _submit();
    if (_locked && _state == AnswerState.right) return;
    if (_locked) _newProblem();
    setState(() => _input = applyKey(_input, k));
  }

  void _showHow() {
    setState(() {
      _hinted = true;
      _setSteps('Working for ${_prob!.q}', _prob!.steps, prob: _prob);
    });
    _revealSteps();
  }

  void _toggleMix() {
    setState(() {
      _mix = !_mix;
      _prob = null;
      if (_mix) {
        _setSteps('Mixed practice: ${_trick.cat}', ['The working for each problem shows here after you answer.']);
      } else {
        _showExample();
      }
    });
    _newProblem();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.bc;
    final color = Palette.forCat(_trick.cat);
    final wide = MediaQuery.sizeOf(context).width >= 760;
    final st = Progress.of(context).stat(_trick.id);

    final ruleCard = BrutalBox(
      color: color,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CategoryBadge(_trick.cat),
              const Spacer(),
              MasteryDots(st.level, color: Palette.ink, onFill: true),
            ],
          ),
          const SizedBox(height: 10),
          Text(_mix ? 'Mix: ${_trick.cat}' : _trick.name, style: Txt.h1.copyWith(color: Palette.ink)),
          const SizedBox(height: 6),
          Text(
            _mix ? 'Random tricks from this category. Good for review once you know them.' : _trick.rule,
            style: Txt.body.copyWith(color: Palette.ink),
          ),
        ],
      ),
    );

    final statsRow = Row(
      children: [
        Expanded(
          child: StatTile(value: '${st.c}', label: 'solved'),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: StatTile(value: '${st.best}', label: 'best run'),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: StatTile(value: st.avg == null ? '–' : '${st.avg!.toStringAsFixed(1)}s', label: 'avg time'),
        ),
      ],
    );

    final problemCard = BrutalBox(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
      child: Column(
        children: [
          if (_mix)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(_locked ? _ptrick.name : 'Which trick fits?', style: Txt.small.copyWith(color: c.muted)),
            ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              _prob?.q ?? '',
              style: Txt.mono(38, w: 800).copyWith(color: c.text),
            ).animate(key: ValueKey(_prob?.q)).fadeIn(duration: 200.ms).slideY(begin: -0.2, end: 0, duration: 220.ms),
          ),
          const SizedBox(height: 14),
          AnswerBox(text: _input, state: _state, shakeKey: _shake),
          const SizedBox(height: 12),
          SizedBox(
            height: 22,
            child: Text(
              _fb,
              style: Txt.body.copyWith(
                fontWeight: FontWeight.w700,
                color: _state == AnswerState.wrong
                    ? (c.text == Palette.ink ? const Color(0xFFC2185B) : Palette.pink)
                    : c.text,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: BrutalButton(
                  'Show how',
                  icon: Icons.lightbulb_outline_rounded,
                  color: null,
                  dense: true,
                  expand: true,
                  onTap: _locked ? null : _showHow,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: BrutalButton(
                  'New problem',
                  icon: Icons.refresh_rounded,
                  color: null,
                  dense: true,
                  expand: true,
                  onTap: _newProblem,
                ),
              ),
            ],
          ),
        ],
      ),
    );

    final steps = KeyedSubtree(
      key: _stepsAnchor,
      child: StepsList(title: _stepsTitle, steps: _steps, revealKey: _stepsKey, color: color),
    );
    final keypad = Keypad(
      onKey: _onKey,
      okLabel: _locked ? 'Next' : 'Check',
      okColor: _locked ? Palette.blue : Palette.yellow,
    );

    return KeypadShortcuts(
      onKey: _onKey,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            _sessionRight > 0 ? '$_sessionRight right this session' : 'Practice',
            style: Txt.h3.copyWith(color: c.text),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: BrutalChip(_mix ? 'Mix: on' : 'Mix', selected: _mix, color: Palette.pink, onTap: _toggleMix),
            ),
          ],
        ),
        body: wide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 8, 12, 24),
                      children: [ruleCard, const SizedBox(height: 16), steps, const SizedBox(height: 16), statsRow],
                    ),
                  ),
                  SizedBox(
                    width: 440,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(12, 8, 20, 24),
                      child: Column(children: [problemCard, const SizedBox(height: 16), keypad]),
                    ),
                  ),
                ],
              )
            : Column(
                children: [
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                      children: [
                        ruleCard,
                        const SizedBox(height: 14),
                        problemCard,
                        const SizedBox(height: 14),
                        steps,
                        const SizedBox(height: 14),
                        statsRow,
                      ],
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: c.bg,
                      border: Border(
                        top: BorderSide(color: c.border, width: B.border),
                      ),
                    ),
                    padding: const EdgeInsets.fromLTRB(10, 8, 12, 4),
                    child: SafeArea(top: false, child: Center(child: keypad)),
                  ),
                ],
              ),
      ),
    );
  }
}
