import 'package:animations/animations.dart';
import 'package:flutter/material.dart';

import '../engine/tricks.dart';

/// Neo-brutalist palette shared with the website.
class Palette {
  static const cream = Color(0xFFFFF6E5);
  static const white = Color(0xFFFFFFFF);
  static const ink = Color(0xFF0B0B0B);
  static const muted = Color(0xFF5A544C);
  static const night = Color(0xFF17161C);
  static const nightSurface = Color(0xFF24222B);
  static const paper = Color(0xFFF5F1E8);

  static const yellow = Color(0xFFFFD43B);
  static const pink = Color(0xFFFF5C8A);
  static const green = Color(0xFF3DDC97);
  static const blue = Color(0xFF6FB7FF);
  static const rose = Color(0xFFFF8FC7);
  static const violet = Color(0xFFB79CFF);
  static const mint = Color(0xFF7BE495);
  static const orange = Color(0xFFFFA94D);

  static const category = {mulCat: yellow, divCat: blue, sqCat: rose, prCat: violet, pcCat: mint, asCat: orange};

  static Color forCat(String cat) => category[cat] ?? yellow;
}

/// Theme-dependent colours, read with `context.bc`.
@immutable
class BrutalColors extends ThemeExtension<BrutalColors> {
  const BrutalColors({
    required this.bg,
    required this.surface,
    required this.text,
    required this.muted,
    required this.border,
    required this.shadow,
  });

  final Color bg, surface, text, muted, border, shadow;

  static const light = BrutalColors(
    bg: Palette.cream,
    surface: Palette.white,
    text: Palette.ink,
    muted: Palette.muted,
    border: Palette.ink,
    shadow: Palette.ink,
  );

  // On a dark page a black outline disappears, so the outline and hard shadow
  // flip to warm paper. Colour fills still carry black text.
  static const dark = BrutalColors(
    bg: Palette.night,
    surface: Palette.nightSurface,
    text: Palette.paper,
    muted: Color(0xFFB4ADA0),
    border: Palette.paper,
    shadow: Palette.paper,
  );

  @override
  BrutalColors copyWith({Color? bg, Color? surface, Color? text, Color? muted, Color? border, Color? shadow}) =>
      BrutalColors(
        bg: bg ?? this.bg,
        surface: surface ?? this.surface,
        text: text ?? this.text,
        muted: muted ?? this.muted,
        border: border ?? this.border,
        shadow: shadow ?? this.shadow,
      );

  @override
  BrutalColors lerp(BrutalColors? other, double t) {
    if (other == null) return this;
    return BrutalColors(
      bg: Color.lerp(bg, other.bg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      text: Color.lerp(text, other.text, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      border: Color.lerp(border, other.border, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
    );
  }
}

extension BrutalContext on BuildContext {
  BrutalColors get bc => Theme.of(this).extension<BrutalColors>()!;
}

/// Shape constants.
class B {
  static const double border = 3;
  static const double radius = 8;
  static const Offset shadow = Offset(4, 4);
  static const Offset shadowBig = Offset(6, 6);
}

/// Text styles. The fonts are variable, so weight is set through the `wght`
/// axis as well as `fontWeight`.
class Txt {
  static TextStyle _g(double size, int w, {double height = 1.2, double ls = 0}) => TextStyle(
    fontFamily: 'SpaceGrotesk',
    fontSize: size,
    fontWeight: FontWeight.values[(w ~/ 100) - 1],
    fontVariations: [FontVariation('wght', w.toDouble())],
    height: height,
    letterSpacing: ls,
  );

  static TextStyle mono(double size, {int w = 600}) => TextStyle(
    fontFamily: 'JetBrainsMono',
    fontSize: size,
    fontWeight: FontWeight.values[(w ~/ 100) - 1],
    fontVariations: [FontVariation('wght', w.toDouble())],
    height: 1.25,
  );

  static final display = _g(34, 700, height: 1.05, ls: -1);
  static final h1 = _g(26, 700, height: 1.1, ls: -0.5);
  static final h2 = _g(20, 700);
  static final h3 = _g(17, 700);
  static final body = _g(15, 500, height: 1.4);
  static final small = _g(13, 500, height: 1.35);
  static final label = _g(12, 700, ls: 0.8);
  static final button = _g(16, 700);
}

ThemeData buildTheme(Brightness b) {
  final c = b == Brightness.light ? BrutalColors.light : BrutalColors.dark;
  final scheme = ColorScheme(
    brightness: b,
    primary: Palette.yellow,
    onPrimary: Palette.ink,
    secondary: Palette.pink,
    onSecondary: Palette.ink,
    error: Palette.pink,
    onError: Palette.ink,
    surface: c.surface,
    onSurface: c.text,
  );
  return ThemeData(
    useMaterial3: true,
    brightness: b,
    colorScheme: scheme,
    scaffoldBackgroundColor: c.bg,
    canvasColor: c.bg,
    fontFamily: 'SpaceGrotesk',
    extensions: [c],
    // Screens slide in along a shared horizontal axis on Android. iOS keeps its
    // native transition so the edge swipe-back gesture still works.
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: SharedAxisPageTransitionsBuilder(transitionType: SharedAxisTransitionType.horizontal),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      },
    ),
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    textTheme: TextTheme(
      displaySmall: Txt.display.copyWith(color: c.text),
      headlineMedium: Txt.h1.copyWith(color: c.text),
      titleLarge: Txt.h2.copyWith(color: c.text),
      titleMedium: Txt.h3.copyWith(color: c.text),
      bodyLarge: Txt.body.copyWith(color: c.text),
      bodyMedium: Txt.body.copyWith(color: c.text),
      bodySmall: Txt.small.copyWith(color: c.muted),
      labelLarge: Txt.button.copyWith(color: c.text),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: c.bg,
      foregroundColor: c.text,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: Txt.h2.copyWith(color: c.text),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(B.radius),
        side: BorderSide(color: c.border, width: B.border),
      ),
      titleTextStyle: Txt.h2.copyWith(color: c.text),
      contentTextStyle: Txt.body.copyWith(color: c.text),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: Palette.ink,
      contentTextStyle: Txt.body.copyWith(color: Palette.paper),
      behavior: SnackBarBehavior.floating,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? Palette.ink : c.text),
      trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? Palette.green : c.surface),
      trackOutlineColor: WidgetStatePropertyAll(c.border),
      trackOutlineWidth: const WidgetStatePropertyAll(2),
    ),
    textSelectionTheme: TextSelectionThemeData(cursorColor: c.text, selectionColor: Palette.yellow),
  );
}
