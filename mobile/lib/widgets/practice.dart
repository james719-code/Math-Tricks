import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../theme/brutal.dart';
import 'brutal.dart';

enum AnswerState { idle, right, wrong }

/// Applies one key press to the typed answer, like the web version does.
String applyKey(String input, String k) {
  if (k == 'del') return input.isEmpty ? input : input.substring(0, input.length - 1);
  if (k == '.') return input.contains('.') ? input : (input.isEmpty ? '0.' : '$input.');
  if (input.length >= 9) return input;
  return input + k;
}

/// Big on-screen number pad: 1–9, ., 0, ⌫ and a wide OK key.
class Keypad extends StatelessWidget {
  const Keypad({super.key, required this.onKey, this.okLabel = 'Check', this.okColor = Palette.yellow});
  final ValueChanged<String> onKey;
  final String okLabel;
  final Color okColor;

  @override
  Widget build(BuildContext context) {
    final c = context.bc;
    Widget key(String k, {Widget? child, Color? color, int flex = 1, String? sem}) => Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Pressable(
          key: ValueKey('key-$k'),
          onTap: () => onKey(k),
          color: color ?? c.surface,
          shadow: const Offset(3, 3),
          padding: const EdgeInsets.symmetric(vertical: 12),
          semanticLabel: sem ?? k,
          child: Center(
            child: child ?? Text(k, style: Txt.mono(24, w: 700).copyWith(color: c.text)),
          ),
        ),
      ),
    );
    Widget row(List<Widget> keys) => Row(children: keys);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 460),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          row([
            key('7'),
            key('8'),
            key('9'),
            key(
              'del',
              sem: 'Delete',
              child: Icon(Icons.backspace_outlined, color: c.text),
            ),
          ]),
          row([key('4'), key('5'), key('6'), key('.', sem: 'Decimal point')]),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 3,
                  child: Column(
                    children: [
                      row([key('1'), key('2'), key('3')]),
                      row([key('0', flex: 3)]),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Pressable(
                      key: const ValueKey('key-ok'),
                      onTap: () => onKey('ok'),
                      color: okColor,
                      shadow: const Offset(3, 3),
                      padding: EdgeInsets.zero,
                      semanticLabel: okLabel,
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.keyboard_return_rounded, color: Palette.ink),
                            const SizedBox(height: 2),
                            Text(
                              okLabel,
                              style: Txt.small.copyWith(fontWeight: FontWeight.w700, color: Palette.ink),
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
        ],
      ),
    );
  }
}

/// Lets a hardware keyboard drive the keypad (tablets, emulators, Chromebooks).
class KeypadShortcuts extends StatelessWidget {
  const KeypadShortcuts({super.key, required this.onKey, required this.child});
  final ValueChanged<String> onKey;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Focus(
      autofocus: true,
      onKeyEvent: (node, e) {
        if (e is! KeyDownEvent && e is! KeyRepeatEvent) return KeyEventResult.ignored;
        final ch = e.character;
        if (ch != null && RegExp(r'^[0-9]$').hasMatch(ch)) {
          onKey(ch);
        } else if (ch == '.' || ch == ',') {
          onKey('.');
        } else if (e.logicalKey == LogicalKeyboardKey.backspace) {
          onKey('del');
        } else if (e.logicalKey == LogicalKeyboardKey.enter || e.logicalKey == LogicalKeyboardKey.numpadEnter) {
          onKey('ok');
        } else {
          return KeyEventResult.ignored;
        }
        return KeyEventResult.handled;
      },
      child: child,
    );
  }
}

/// The typed answer, with a blinking caret, a green flash when right and a
/// shake when wrong.
class AnswerBox extends StatelessWidget {
  const AnswerBox({super.key, required this.text, required this.state, required this.shakeKey});
  final String text;
  final AnswerState state;
  final int shakeKey;

  @override
  Widget build(BuildContext context) {
    final c = context.bc;
    final color = switch (state) {
      AnswerState.right => Palette.green,
      AnswerState.wrong => Palette.pink,
      AnswerState.idle => c.surface,
    };
    final fg = state == AnswerState.idle ? c.text : Palette.ink;
    Widget box = AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      constraints: const BoxConstraints(minWidth: 180, minHeight: 64),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(B.radius),
        border: Border.all(color: c.border, width: B.border),
        boxShadow: [BoxShadow(color: c.shadow, offset: B.shadow)],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(text.isEmpty ? ' ' : text, style: Txt.mono(34, w: 800).copyWith(color: fg)),
          if (state == AnswerState.idle)
            // The caret blinks forever; its own layer keeps that from repainting the screen.
            RepaintBoundary(
              child: Container(
                width: 3,
                height: 34,
                margin: const EdgeInsets.only(left: 3),
                color: c.text,
              ).animate(onPlay: (a) => a.repeat(reverse: true)).fadeOut(duration: 500.ms, curve: Curves.easeInOut),
            ),
        ],
      ),
    );
    if (state == AnswerState.wrong) {
      box = box.animate(key: ValueKey('shake$shakeKey')).shake(hz: 6, offset: const Offset(8, 0), duration: 380.ms);
    } else if (state == AnswerState.right) {
      box = box
          .animate(key: ValueKey('pop$shakeKey'))
          .scaleXY(begin: 1, end: 1.06, duration: 120.ms)
          .then()
          .scaleXY(end: 1 / 1.06, duration: 160.ms);
    }
    return Semantics(liveRegion: true, label: 'Your answer ${text.isEmpty ? 'empty' : text}', child: box);
  }
}

/// The worked steps, revealed one after another.
class StepsList extends StatelessWidget {
  const StepsList({super.key, required this.title, required this.steps, required this.revealKey, this.color});
  final String title;
  final List<String> steps;
  final Object revealKey;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.bc;
    return BrutalBox(
      key: ValueKey(revealKey),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Txt.h3.copyWith(color: c.text)),
          const SizedBox(height: 10),
          for (var i = 0; i < steps.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: i == steps.length - 1 ? Palette.green : (color ?? Palette.yellow),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: c.border, width: 2),
                    ),
                    child: Text('${i + 1}', style: Txt.mono(12, w: 800).copyWith(color: Palette.ink)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        steps[i],
                        style: Txt.mono(15, w: i == steps.length - 1 ? 800 : 500).copyWith(color: c.text),
                      ),
                    ),
                  ),
                ],
              ).animate(delay: (110 * i).ms).fadeIn(duration: 220.ms).slideX(begin: -0.08, end: 0),
            ),
        ],
      ),
    );
  }
}
