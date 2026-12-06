import 'package:flutter/widgets.dart';

import 'tokens.g.dart';

export 'tokens.g.dart';

/// The app's look: one of the two themes from tokens.json, handed down the tree.
/// There is no Material theme: the design system has no ripples, no shadows and no rounding.
class SudokuTheme extends InheritedWidget {
  final InkColors colors;
  const SudokuTheme({super.key, required this.colors, required super.child});

  static InkColors of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SudokuTheme>()?.colors ?? InkColors.light;

  @override
  bool updateShouldNotify(SudokuTheme old) => old.colors != colors;
}

FontWeight _weight(int w) => switch (w) {
  300 => FontWeight.w300,
  500 => FontWeight.w500,
  _ => FontWeight.w400,
};

/// A text style from a token, in one colour.
TextStyle inkStyle(InkType t, Color color, {double? fontSize, double? lineHeight, bool tabular = false}) {
  final size = fontSize ?? t.fontSize;
  return TextStyle(
    fontFamily: Tokens.fontFamily,
    fontFamilyFallback: const ['Helvetica Neue', 'Arial'],
    fontSize: size,
    height: (lineHeight ?? t.lineHeight) / t.fontSize * (t.fontSize / size),
    fontWeight: _weight(t.weight),
    letterSpacing: t.letterSpacingEm * size,
    color: color,
    fontFeatures: tabular ? const [FontFeature.tabularFigures()] : null,
    leadingDistribution: TextLeadingDistribution.even,
  );
}

/// Motion: only background and tone change, 120–160ms, ease-out.
const Duration inkFade = Duration(milliseconds: 160);
const Curve inkCurve = Curves.easeOut;

/// The width every board, tool row and keypad shares: 9 × cell.
const double boardWidth = Tokens.cell * 9;
