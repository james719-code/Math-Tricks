import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:math_tricks/main.dart';
import 'package:math_tricks/screens/trick_screen.dart';
import 'package:math_tricks/state/progress_store.dart';
import 'package:math_tricks/widgets/practice.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProgressStore> _store([Map<String, Object> values = const {}]) async {
  SharedPreferences.setMockInitialValues(values);
  return ProgressStore(await SharedPreferences.getInstance());
}

void main() {
  testWidgets('first launch shows onboarding, then the home screen', (tester) async {
    final store = await _store();
    await tester.pumpWidget(MathTricksApp(store: store));
    await tester.pumpAndSettle();
    expect(find.text('Learn a trick'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('Math Tricks'), findsOneWidget);
    expect(find.text('Tricks'), findsOneWidget); // bottom nav
    expect(store.onboarded, isTrue);
  });

  testWidgets('a trick can be answered with the keypad and is recorded', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final store = await _store();
    store.finishOnboarding();
    await tester.pumpWidget(MathTricksApp(store: store));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Multiply by 11').hitTestable().first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));
    expect(find.byType(TrickScreen), findsOneWidget);
    // Type a deliberately wrong answer: 0.
    await tester.tap(find.byKey(const ValueKey('key-0')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('key-ok')));
    await tester.pump(const Duration(milliseconds: 800));
    expect(find.textContaining('Not quite'), findsOneWidget);
    expect(store.stat('x11').n, 1);
    expect(store.stat('x11').c, 0);
    // Let delayed step animations finish before the tree is torn down.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
  });

  test('applyKey follows the web rules', () {
    expect(applyKey('', '.'), '0.');
    expect(applyKey('1.', '.'), '1.');
    expect(applyKey('12', 'del'), '1');
    expect(applyKey('123456789', '1'), '123456789');
  });

  test('day streak counts consecutive days', () async {
    final s = await _store();
    s.recordTrick('x2', correct: true, hinted: false, secs: 2);
    expect(s.currentStreak, 1);
    expect(s.todayCorrect, 1);
    expect(s.stat('x2').best, 1);
  });
}
