import 'package:flutter/material.dart';

import '../engine/tricks.dart';
import '../state/progress_store.dart';
import '../theme/brutal.dart';

/// A box with a thick outline and a hard, unblurred offset shadow.
class BrutalBox extends StatelessWidget {
  const BrutalBox({
    super.key,
    required this.child,
    this.color,
    this.padding = const EdgeInsets.all(16),
    this.shadow = B.shadow,
    this.radius = B.radius,
    this.width,
  });

  final Widget child;
  final Color? color;
  final EdgeInsetsGeometry padding;
  final Offset shadow;
  final double radius;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final c = context.bc;
    return Container(
      width: width,
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? c.surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: c.border, width: B.border),
        boxShadow: shadow == Offset.zero ? null : [BoxShadow(color: c.shadow, offset: shadow)],
      ),
      child: child,
    );
  }
}

/// A pressable brutal surface: it sinks into its shadow while held.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    required this.onTap,
    this.color,
    this.padding = const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
    this.shadow = B.shadow,
    this.radius = B.radius,
    this.semanticLabel,
    this.haptic = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final Color? color;
  final EdgeInsetsGeometry padding;
  final Offset shadow;
  final double radius;
  final String? semanticLabel;
  final bool haptic;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool v) {
    if (widget.onTap == null) return;
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.bc;
    final enabled = widget.onTap != null;
    final off = _down ? Offset.zero : widget.shadow;
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _set(true),
        onTapUp: (_) => _set(false),
        onTapCancel: () => _set(false),
        onTap: enabled
            ? () {
                if (widget.haptic) Progress.read(context).tap();
                widget.onTap!();
              }
            : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 70),
          curve: Curves.easeOut,
          transform: Matrix4.translationValues(widget.shadow.dx - off.dx, widget.shadow.dy - off.dy, 0),
          padding: widget.padding,
          decoration: BoxDecoration(
            color: enabled ? (widget.color ?? c.surface) : c.bg,
            borderRadius: BorderRadius.circular(widget.radius),
            border: Border.all(color: enabled ? c.border : c.muted, width: B.border),
            boxShadow: off == Offset.zero || !enabled ? null : [BoxShadow(color: c.shadow, offset: off)],
          ),
          child: widget.child,
        ),
      ),
    );
  }
}

/// A full-width or inline button with a label and optional icon.
class BrutalButton extends StatelessWidget {
  const BrutalButton(
    this.label, {
    super.key,
    required this.onTap,
    this.icon,
    this.color = Palette.yellow,
    this.expand = false,
    this.dense = false,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final Color? color;
  final bool expand;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final filled = color != null;
    final fg = filled ? Palette.ink : context.bc.text;
    final row = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[Icon(icon, size: dense ? 18 : 20, color: fg), const SizedBox(width: 8)],
        Flexible(
          child: Text(
            label,
            style: (dense ? Txt.small.copyWith(fontWeight: FontWeight.w700) : Txt.button).copyWith(color: fg),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
    return Pressable(
      onTap: onTap,
      color: color,
      padding: dense
          ? const EdgeInsets.symmetric(horizontal: 12, vertical: 9)
          : const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      shadow: dense ? const Offset(3, 3) : B.shadow,
      child: row,
    );
  }
}

/// A selectable chip.
class BrutalChip extends StatelessWidget {
  const BrutalChip(this.label, {super.key, required this.selected, required this.onTap, this.color = Palette.yellow});

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = context.bc;
    return Semantics(
      selected: selected,
      child: Pressable(
        onTap: onTap,
        color: selected ? color : c.surface,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        shadow: selected ? const Offset(3, 3) : const Offset(2, 2),
        radius: 999,
        child: Text(
          label,
          style: Txt.small.copyWith(fontWeight: FontWeight.w700, color: selected ? Palette.ink : c.text),
        ),
      ),
    );
  }
}

/// A small coloured tag naming a category.
class CategoryBadge extends StatelessWidget {
  const CategoryBadge(this.cat, {super.key, this.short = false});
  final String cat;
  final bool short;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Palette.forCat(cat),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: context.bc.border, width: 2),
      ),
      child: Text(
        '${catGlyph[cat]}  ${(short ? catShort[cat]! : cat).toUpperCase()}',
        style: Txt.label.copyWith(color: Palette.ink, fontSize: 11),
      ),
    );
  }
}

/// A big number with a label underneath.
class StatTile extends StatelessWidget {
  const StatTile({super.key, required this.value, required this.label, this.color, this.icon});
  final String value;
  final String label;
  final Color? color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final fg = color != null ? Palette.ink : context.bc.text;
    return BrutalBox(
      color: color,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[Icon(icon, size: 18, color: fg), const SizedBox(width: 4)],
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(value, style: Txt.mono(26, w: 800).copyWith(color: fg)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: Txt.small.copyWith(color: fg),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

/// Three dots showing how well a trick is known.
class MasteryDots extends StatelessWidget {
  const MasteryDots(this.level, {super.key, this.color = Palette.green, this.onFill = false});
  final int level;
  final Color color;

  /// Drawn on a colour fill: use ink outlines in both themes.
  final bool onFill;

  @override
  Widget build(BuildContext context) {
    final c = context.bc;
    return Semantics(
      label: level == 3 ? 'Mastered' : '$level of 3',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 3; i++)
            Container(
              width: 10,
              height: 10,
              margin: const EdgeInsets.only(left: 3),
              decoration: BoxDecoration(
                color: i < level ? color : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(color: onFill ? Palette.ink : c.border, width: 2),
              ),
            ),
        ],
      ),
    );
  }
}

/// Uppercase section heading.
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 22, bottom: 10),
    child: Row(
      children: [
        Expanded(
          child: Text(text.toUpperCase(), style: Txt.label.copyWith(color: context.bc.muted)),
        ),
        ?trailing,
      ],
    ),
  );
}

/// A thin horizontal progress bar with an outline.
class BrutalBar extends StatelessWidget {
  const BrutalBar({super.key, required this.value, this.color = Palette.green, this.height = 14});
  final double value;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.bc;
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(height),
        border: Border.all(color: c.border, width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      alignment: Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: value.clamp(0, 1).toDouble(),
        heightFactor: 1,
        child: AnimatedContainer(duration: const Duration(milliseconds: 300), color: color),
      ),
    );
  }
}
