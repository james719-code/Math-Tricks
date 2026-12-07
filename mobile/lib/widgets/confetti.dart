import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/brutal.dart';

/// Fires a one-off burst of neo-brutal confetti (flat colour shapes with ink
/// outlines) over the whole app. Does nothing when the system asks for
/// reduced motion.
void celebrate(BuildContext context) {
  if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) return;
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => IgnorePointer(child: _Confetti(onDone: () => entry.remove())),
  );
  overlay.insert(entry);
}

class _Piece {
  _Piece(Random r)
    : x0 = 0.5 + (r.nextDouble() - 0.5) * 0.2,
      vx = (r.nextDouble() - 0.5) * 1.6,
      vy = -(0.9 + r.nextDouble() * 0.9),
      spin = (r.nextDouble() - 0.5) * 14,
      angle0 = r.nextDouble() * pi,
      size = 9 + r.nextDouble() * 7,
      shape = r.nextInt(3),
      color = _colors[r.nextInt(_colors.length)];

  static const _colors = [
    Palette.yellow,
    Palette.pink,
    Palette.green,
    Palette.blue,
    Palette.violet,
    Palette.orange,
    Palette.white,
  ];

  final double x0, vx, vy, spin, angle0, size;
  final int shape; // 0 square, 1 circle, 2 triangle
  final Color color;
}

class _Confetti extends StatefulWidget {
  const _Confetti({required this.onDone});
  final VoidCallback onDone;

  @override
  State<_Confetti> createState() => _ConfettiState();
}

class _ConfettiState extends State<_Confetti> with SingleTickerProviderStateMixin {
  static const _seconds = 1.8;
  late final _pieces = List.generate(70, (_) => _Piece(Random()));
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: (_seconds * 1000).round()),
    )..forward().whenComplete(widget.onDone);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(size: Size.infinite, painter: _ConfettiPainter(_pieces, _c)),
  );
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.pieces, this.progress) : super(repaint: progress);
  final List<_Piece> pieces;
  final Animation<double> progress;

  static const _gravity = 2.0; // screen heights per second²
  static const _y0 = 0.42;

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value * _ConfettiState._seconds;
    final fade = progress.value < 0.75 ? 1.0 : (1 - progress.value) / 0.25;
    final fill = Paint();
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = Palette.ink.withValues(alpha: fade);
    for (final p in pieces) {
      final x = (p.x0 + p.vx * t) * size.width;
      final y = (_y0 + p.vy * t + 0.5 * _gravity * t * t) * size.height;
      if (y > size.height + 20) continue;
      fill.color = p.color.withValues(alpha: fade);
      canvas
        ..save()
        ..translate(x, y)
        ..rotate(p.angle0 + p.spin * t);
      final h = p.size / 2;
      switch (p.shape) {
        case 0:
          final rect = Rect.fromCenter(center: Offset.zero, width: p.size, height: p.size * 0.6);
          canvas
            ..drawRect(rect, fill)
            ..drawRect(rect, stroke);
        case 1:
          canvas
            ..drawCircle(Offset.zero, h * 0.8, fill)
            ..drawCircle(Offset.zero, h * 0.8, stroke);
        default:
          final path = Path()
            ..moveTo(0, -h)
            ..lineTo(h, h)
            ..lineTo(-h, h)
            ..close();
          canvas
            ..drawPath(path, fill)
            ..drawPath(path, stroke);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => false;
}
