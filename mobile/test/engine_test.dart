import 'package:flutter_test/flutter_test.dart';
import 'package:math_tricks/engine/drill.dart';
import 'package:math_tricks/engine/tricks.dart';
import 'package:math_tricks/engine/util.dart';

void main() {
  test('there are 102 tricks in 6 categories with unique ids', () {
    expect(tricks.length, 102);
    expect(categories.length, 6);
    expect(tricks.map((t) => t.id).toSet().length, tricks.length);
  });

  test('every trick generates correct answers and steps that end on them', () {
    var checked = 0;
    for (final t in tricks) {
      for (var i = 0; i < 40; i++) {
        final p = t.gen();
        expect(p.ans.isFinite, isTrue, reason: '${t.id}: ${p.q}');
        expect(p.steps, isNotEmpty, reason: t.id);
        expect(
          p.steps.last.endsWith(fmt(p.ans)),
          isTrue,
          reason: '${t.id}: ${p.q} -> last step "${p.steps.last}" should end with ${fmt(p.ans)}',
        );
        expect(
          p.steps.any((s) => s.contains('.0 ') || s.endsWith('.0')),
          isFalse,
          reason: '${t.id}: stray ".0" in ${p.steps}',
        );
        checked++;
      }
    }
    expect(checked, 4080);
  });

  test('answers match a direct calculation for parsable questions', () {
    for (final t in tricks) {
      for (var i = 0; i < 20; i++) {
        final p = t.gen();
        final m = RegExp(r'^([\d.]+) ([×÷+−]) ([\d.]+)$').firstMatch(p.q);
        if (m == null) continue;
        final a = double.parse(m[1]!), b = double.parse(m[3]!);
        final v = switch (m[2]) {
          '×' => a * b,
          '÷' => a / b,
          '+' => a + b,
          _ => a - b,
        };
        expect(sameAnswer(p.ans, v), isTrue, reason: '${t.id}: ${p.q} = ${p.ans}, expected $v');
      }
    }
  });

  test('drill problems are whole-number and correct', () {
    for (final op in drillOps) {
      for (final l in drillLevels) {
        for (var i = 0; i < 50; i++) {
          final p = drillProblem(op, l);
          final parts = p.q.split(' ');
          final a = int.parse(parts[0]), b = int.parse(parts[2]);
          final v = switch (op) {
            '+' => a + b,
            '−' => a - b,
            '×' => a * b,
            _ => a ~/ b,
          };
          expect(p.ans, v);
          expect(p.ans >= 0, isTrue);
        }
      }
    }
  });

  test('fmt matches the web formatting', () {
    expect(fmt(12), '12');
    expect(fmt(12.0), '12');
    expect(fmt(2.5), '2.5');
    expect(fmt(1 / 3), '0.3333');
    expect(fmt(0.1 + 0.2), '0.3');
  });
}
