import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../engine/drill.dart';
import '../engine/tricks.dart';

class TrickStat {
  TrickStat({this.n = 0, this.c = 0, this.best = 0, this.run = 0, List<double>? times}) : times = times ?? [];

  int n; // attempts
  int c; // correct
  int best; // best unaided run
  int run; // current unaided run
  List<double> times; // last 10 correct-answer times, seconds

  double? get avg => times.isEmpty ? null : times.reduce((a, b) => a + b) / times.length;
  double get accuracy => n == 0 ? 0 : c / n;

  /// 0 = untouched, 1 = solved once, 2 = run of 3, 3 = mastered (run of 5).
  int get level => best >= 5
      ? 3
      : best >= 3
      ? 2
      : c > 0
      ? 1
      : 0;

  Map<String, dynamic> toJson() => {'n': n, 'c': c, 'best': best, 'run': run, 'times': times};

  factory TrickStat.fromJson(Map<String, dynamic> j) => TrickStat(
    n: j['n'] ?? 0,
    c: j['c'] ?? 0,
    best: j['best'] ?? 0,
    run: j['run'] ?? 0,
    times: [for (final t in (j['times'] as List? ?? [])) (t as num).toDouble()],
  );
}

/// Everything the app remembers, saved on this device only.
class ProgressStore extends ChangeNotifier {
  ProgressStore(this._prefs) {
    _load();
  }

  static const _key = 'mt-v1';
  final SharedPreferences _prefs;

  Map<String, TrickStat> stats = {};
  Map<String, int> drillBest = {};
  String dayDate = '';
  int dayN = 0, dayC = 0;
  int dayStreak = 0;
  String lastActive = '';
  String lastTrick = 'x11';
  int drillGames = 0;

  ThemeMode themeMode = ThemeMode.system;
  bool haptics = true;
  bool onboarded = false;
  Set<String> drillOpsSel = drillOps.toSet();
  String drillLevel = 'Medium';
  int drillTime = 60;

  static String _today() {
    final d = DateTime.now();
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  static String _yesterday() {
    final d = DateTime.now().subtract(const Duration(days: 1));
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  void _load() {
    final raw = _prefs.getString(_key);
    if (raw == null) return;
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      stats = {
        for (final e in (j['t'] as Map<String, dynamic>? ?? {}).entries)
          e.key: TrickStat.fromJson(e.value as Map<String, dynamic>),
      };
      drillBest = {for (final e in (j['d'] as Map<String, dynamic>? ?? {}).entries) e.key: (e.value as num).toInt()};
      final day = j['day'] as Map<String, dynamic>? ?? {};
      dayDate = day['date'] ?? '';
      dayN = day['n'] ?? 0;
      dayC = day['c'] ?? 0;
      dayStreak = j['streak'] ?? 0;
      lastActive = j['lastActive'] ?? '';
      lastTrick = j['last'] ?? 'x11';
      drillGames = j['games'] ?? 0;
      themeMode = ThemeMode.values[(j['theme'] ?? 0) as int];
      haptics = j['haptics'] ?? true;
      onboarded = j['onboarded'] ?? false;
      final ops = (j['dOps'] as List?)?.cast<String>();
      if (ops != null && ops.isNotEmpty) drillOpsSel = ops.toSet();
      drillLevel = j['dLvl'] ?? 'Medium';
      drillTime = j['dTime'] ?? 60;
    } catch (_) {
      // A damaged save starts fresh rather than crashing the app.
    }
  }

  Future<void> _save() async {
    await _prefs.setString(
      _key,
      jsonEncode({
        't': stats.map((k, v) => MapEntry(k, v.toJson())),
        'd': drillBest,
        'day': {'date': dayDate, 'n': dayN, 'c': dayC},
        'streak': dayStreak,
        'lastActive': lastActive,
        'last': lastTrick,
        'games': drillGames,
        'theme': themeMode.index,
        'haptics': haptics,
        'onboarded': onboarded,
        'dOps': drillOpsSel.toList(),
        'dLvl': drillLevel,
        'dTime': drillTime,
      }),
    );
  }

  void _commit() {
    notifyListeners();
    _save();
  }

  void _rollDay() {
    final t = _today();
    if (dayDate != t) {
      dayDate = t;
      dayN = 0;
      dayC = 0;
    }
  }

  /// Day streak still alive (practised today or yesterday)?
  int get currentStreak => (lastActive == _today() || lastActive == _yesterday()) ? dayStreak : 0;
  int get todayCorrect => dayDate == _today() ? dayC : 0;
  int get todayAttempts => dayDate == _today() ? dayN : 0;
  bool get practisedToday => lastActive == _today();

  void _markActive() {
    final t = _today();
    if (lastActive == t) return;
    dayStreak = lastActive == _yesterday() ? dayStreak + 1 : 1;
    lastActive = t;
  }

  TrickStat stat(String id) => stats[id] ?? TrickStat();

  /// Records one trick attempt. Returns the updated stat.
  TrickStat recordTrick(String id, {required bool correct, required bool hinted, required double secs}) {
    _rollDay();
    final s = stats.putIfAbsent(id, () => TrickStat());
    s.n++;
    dayN++;
    if (correct) {
      s.c++;
      dayC++;
      s.times = [...s.times, secs].reversed.take(10).toList().reversed.toList();
      if (!hinted) {
        s.run++;
        if (s.run > s.best) s.best = s.run;
      }
      _markActive();
    } else {
      s.run = 0;
    }
    _commit();
    return s;
  }

  /// Records a drill answer toward today's totals.
  void recordDrillAnswer(bool correct) {
    _rollDay();
    dayN++;
    if (correct) {
      dayC++;
      _markActive();
    }
    _commit();
  }

  /// Saves a finished drill. Returns true if it is a new best.
  bool finishDrill(int score) {
    final k = drillKey(drillOpsSel, drillLevel, drillTime);
    final prev = drillBest[k];
    drillGames++;
    final isBest = prev == null || score > prev;
    if (isBest) drillBest[k] = score;
    _commit();
    return isBest;
  }

  int? get currentDrillBest => drillBest[drillKey(drillOpsSel, drillLevel, drillTime)];

  void setLastTrick(String id) {
    if (lastTrick == id) return;
    lastTrick = id;
    _commit();
  }

  void setDrill({Set<String>? ops, String? level, int? time}) {
    if (ops != null) drillOpsSel = ops;
    if (level != null) drillLevel = level;
    if (time != null) drillTime = time;
    _commit();
  }

  void setTheme(ThemeMode m) {
    themeMode = m;
    _commit();
  }

  void setHaptics(bool v) {
    haptics = v;
    _commit();
  }

  void finishOnboarding() {
    onboarded = true;
    _commit();
  }

  void replayOnboarding() {
    onboarded = false;
    _commit();
  }

  Future<void> resetProgress() async {
    stats = {};
    drillBest = {};
    dayDate = '';
    dayN = dayC = dayStreak = drillGames = 0;
    lastActive = '';
    lastTrick = 'x11';
    _commit();
  }

  // ----- derived numbers for the progress screen -----
  int get totalAttempts => stats.values.fold(0, (a, s) => a + s.n);
  int get totalCorrect => stats.values.fold(0, (a, s) => a + s.c);
  int get triedCount => stats.values.where((s) => s.n > 0).length;
  int get masteredCount => stats.values.where((s) => s.level == 3).length;

  double catAccuracy(String cat) {
    var n = 0, c = 0;
    for (final t in tricksIn(cat)) {
      final s = stats[t.id];
      if (s != null) {
        n += s.n;
        c += s.c;
      }
    }
    return n == 0 ? 0 : c / n;
  }

  int catMastered(String cat) => tricksIn(cat).where((t) => stat(t.id).level == 3).length;

  /// Tricks tried at least 3 times with the lowest accuracy first.
  List<Trick> get weakest {
    final list = tricks.where((t) => stat(t.id).n >= 3 && stat(t.id).accuracy < 0.9).toList()
      ..sort((a, b) => stat(a.id).accuracy.compareTo(stat(b.id).accuracy));
    return list.take(5).toList();
  }

  // ----- feedback -----
  void tap() {
    if (haptics) HapticFeedback.selectionClick();
  }

  void good() {
    if (haptics) HapticFeedback.mediumImpact();
  }

  void bad() {
    if (haptics) HapticFeedback.heavyImpact();
  }
}

/// Makes the store available below it in the tree.
class Progress extends InheritedNotifier<ProgressStore> {
  const Progress({super.key, required ProgressStore store, required super.child}) : super(notifier: store);

  static ProgressStore of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<Progress>()!.notifier!;

  /// Reads the store without rebuilding when it changes.
  static ProgressStore read(BuildContext context) => context.getInheritedWidgetOfExactType<Progress>()!.notifier!;
}

/// The trick of the day, stable for the whole date.
Trick trickOfTheDay() {
  final d = DateTime.now();
  final seed = d.year * 372 + d.month * 31 + d.day;
  return tricks[(seed * 7919) % tricks.length];
}
