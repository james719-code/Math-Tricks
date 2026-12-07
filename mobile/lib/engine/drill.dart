import 'util.dart';

const drillOps = ['+', '−', '×', '÷'];
const drillLevels = ['Easy', 'Medium', 'Hard'];
const drillTimes = [30, 60, 120];

class DrillProblem {
  const DrillProblem(this.q, this.ans);
  final String q;
  final int ans;
}

List<int> _pair(String l, List<int> easy, List<int> med, List<int> hard) {
  final p = l == 'Easy'
      ? easy
      : l == 'Medium'
      ? med
      : hard;
  return [r(p[0], p[1]), r(p[2], p[3])];
}

DrillProblem drillProblem(String op, String level) {
  switch (op) {
    case '+':
      final v = _pair(level, [2, 20, 2, 20], [10, 99, 10, 99], [100, 999, 10, 999]);
      return DrillProblem('${v[0]} + ${v[1]}', v[0] + v[1]);
    case '−':
      var v = _pair(level, [2, 20, 2, 20], [10, 99, 10, 99], [100, 999, 10, 999]);
      if (v[1] > v[0]) v = [v[1], v[0]];
      return DrillProblem('${v[0]} − ${v[1]}', v[0] - v[1]);
    case '×':
      final v = _pair(level, [2, 9, 2, 9], [2, 12, 11, 25], [11, 30, 11, 30]);
      return DrillProblem('${v[0]} × ${v[1]}', v[0] * v[1]);
    default:
      final v = _pair(level, [2, 9, 2, 9], [2, 12, 3, 15], [6, 19, 6, 25]);
      return DrillProblem('${v[0] * v[1]} ÷ ${v[0]}', v[1]);
  }
}

/// Key under which the best score for a set of drill settings is stored.
String drillKey(Set<String> ops, String level, int time) => '${(ops.toList()..sort()).join()}|$level|$time';
