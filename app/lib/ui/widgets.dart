// Small parts of the design system: buttons, the navigation bar, segmented
// choices, the seal and the stat columns. Straight corners, no shadows, only
// background and tone change on press.
import 'package:flutter/widgets.dart';

import '../l10n/strings.dart';
import 'icons.dart';
import 'theme.dart';

/// A tap target that darkens to kasumi while pressed, or stays inverted when [on].
class Pressable extends StatefulWidget {
  final VoidCallback? onTap;
  final Widget Function(BuildContext context, bool pressed) builder;
  final String? label;
  final bool? selected;
  const Pressable({super.key, required this.onTap, required this.builder, this.label, this.selected});

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      selected: widget.selected,
      label: widget.label,
      excludeSemantics: widget.label != null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => _set(true) : null,
        onTapUp: enabled ? (_) => _set(false) : null,
        onTapCancel: enabled ? () => _set(false) : null,
        onTap: widget.onTap,
        child: widget.builder(context, _down && enabled),
      ),
    );
  }
}

/// A 44px icon button for the navigation bar.
class NavIcon extends StatelessWidget {
  final InkIcon icon;
  final String label;
  final VoidCallback? onTap;
  final bool on;
  const NavIcon(this.icon, {super.key, required this.label, this.onTap, this.on = false});

  @override
  Widget build(BuildContext context) {
    final c = SudokuTheme.of(context);
    return Pressable(
      onTap: onTap,
      label: label,
      selected: on ? true : null,
      builder: (context, pressed) => AnimatedContainer(
        duration: inkFade,
        curve: inkCurve,
        width: 44,
        height: 44,
        color: on ? c.sumi : (pressed ? c.kasumi : const Color(0x00000000)),
        alignment: Alignment.center,
        child: InkIconView(icon, color: on ? c.onSumi : (onTap == null ? c.sen : c.sumi)),
      ),
    );
  }
}

/// The bar on top of every screen: a button at each edge, the music switch on the axis.
class NavBar extends StatelessWidget {
  final Widget? leading;
  final Widget? trailing;
  final Widget center;
  const NavBar({super.key, this.leading, this.trailing, required this.center});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Tokens.space2),
      child: SizedBox(
        height: 44,
        child: Row(
          children: [
            SizedBox(width: 44, child: leading),
            Expanded(child: Center(child: center)),
            SizedBox(width: 44, child: trailing),
          ],
        ),
      ),
    );
  }
}

/// The music switch: one setting with the line in Settings.
class MusicToggle extends StatelessWidget {
  final bool on;
  final VoidCallback onTap;
  const MusicToggle({super.key, required this.on, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final t = Strings.of(context);
    return NavIcon(
      on ? InkIcon.sound : InkIcon.mute,
      label: '${t.music}: ${on ? t.musicTitle : t.silence}',
      onTap: onTap,
    );
  }
}

enum ButtonKind { sumi, quiet }

/// A 48px button, 9 × cell wide by default: ink-filled for the one main action, quiet for the rest.
class InkButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final ButtonKind kind;
  final double width;
  const InkButton(this.label, {super.key, this.onTap, this.kind = ButtonKind.sumi, this.width = boardWidth});

  @override
  Widget build(BuildContext context) {
    final c = SudokuTheme.of(context);
    final enabled = onTap != null;
    final sumi = kind == ButtonKind.sumi;
    return Pressable(
      onTap: onTap,
      label: label,
      builder: (context, pressed) {
        final bg = !enabled
            ? const Color(0x00000000)
            : sumi
            ? c.sumi
            : (pressed ? c.kasumi : const Color(0x00000000));
        final fg = !enabled ? c.sen : (sumi ? c.onSumi : c.sumi);
        return AnimatedContainer(
          duration: inkFade,
          curve: inkCurve,
          width: width,
          constraints: const BoxConstraints(minHeight: Tokens.space12),
          padding: const EdgeInsets.symmetric(horizontal: Tokens.space6),
          decoration: BoxDecoration(
            color: bg,
            border: Border.all(color: enabled ? c.sumi : c.sen, width: Tokens.strokeCell),
          ),
          alignment: Alignment.center,
          child: Opacity(
            opacity: sumi && pressed ? 0.8 : 1,
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: inkStyle(InkType.uiBody, fg).copyWith(letterSpacing: 0.04 * InkType.uiBody.fontSize),
            ),
          ),
        );
      },
    );
  }
}

/// Small text on the axis.
class InkText extends StatelessWidget {
  final String text;
  final InkType type;
  final Color Function(InkColors c) color;
  final TextAlign align;
  final bool tabular;
  const InkText(
    this.text,
    this.type, {
    super.key,
    required this.color,
    this.align = TextAlign.center,
    this.tabular = false,
  });

  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: align,
    style: inkStyle(type, color(SudokuTheme.of(context)), tabular: tabular),
  );
}

class SegOption<T> {
  final T value;
  final String label;
  final Widget? glyph;
  const SegOption(this.value, this.label, {this.glyph});
}

/// Options on hairlines; the chosen one inverts. [columns] lays them out as a grid.
class Segmented<T> extends StatelessWidget {
  final List<SegOption<T>> options;
  final T value;
  final ValueChanged<T> onChanged;
  final int? columns;
  const Segmented({super.key, required this.options, required this.value, required this.onChanged, this.columns});

  @override
  Widget build(BuildContext context) {
    final c = SudokuTheme.of(context);
    final cols = columns ?? options.length;
    final rows = <List<SegOption<T>>>[];
    for (var i = 0; i < options.length; i += cols) {
      rows.add(options.sublist(i, (i + cols).clamp(0, options.length)));
    }
    final grid = columns != null;
    Widget cell(SegOption<T> o) {
      final on = o.value == value;
      return Expanded(
        child: Pressable(
          onTap: () => onChanged(o.value),
          label: o.label,
          selected: on,
          builder: (context, pressed) => AnimatedContainer(
            duration: inkFade,
            curve: inkCurve,
            constraints: BoxConstraints(minHeight: o.glyph != null ? 56 : (grid ? 44 : Tokens.space12)),
            color: on ? c.sumi : (pressed ? c.kasumi : c.kami),
            padding: const EdgeInsets.symmetric(horizontal: Tokens.space1, vertical: Tokens.space1),
            alignment: Alignment.center,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (o.glyph != null) ...[
                  SizedBox(height: 20, child: Center(child: o.glyph)),
                  const SizedBox(height: Tokens.space1),
                ],
                Text(
                  o.label,
                  maxLines: 1,
                  overflow: TextOverflow.visible,
                  softWrap: false,
                  style: inkStyle(InkType.uiBody, on ? c.onSumi : c.sumi, tabular: true),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      width: boardWidth,
      decoration: BoxDecoration(
        color: c.sen,
        border: Border.all(color: c.sen, width: Tokens.strokeCell),
      ),
      child: Column(
        children: [
          for (var r = 0; r < rows.length; r++) ...[
            if (r > 0) const SizedBox(height: Tokens.strokeCell),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var k = 0; k < cols; k++) ...[
                    if (k > 0) const SizedBox(width: Tokens.strokeCell),
                    if (k < rows[r].length) cell(rows[r][k]) else Expanded(child: Container(color: c.kami)),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Level depth as squares: one filled for Easy, four for Master. Also the tutorial's steps.
class LevelMarks extends StatelessWidget {
  final int level;
  final Color on;
  final Color off;
  final int count;
  final double mark;
  const LevelMarks({
    super.key,
    required this.level,
    required this.on,
    required this.off,
    this.count = 4,
    this.mark = 6,
  });

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var i = 0; i < count; i++) ...[
        if (i > 0) SizedBox(width: mark > 6 ? Tokens.space1 : 3),
        Container(
          width: mark,
          height: mark,
          decoration: BoxDecoration(
            color: i < level ? on : null,
            border: Border.all(color: i < level ? on : off, width: Tokens.strokeCell),
          ),
        ),
      ],
    ],
  );
}

/// The seal: a sumi square split 3 × 3 by on-sumi lines; outlined for "not solved".
class Seal extends StatelessWidget {
  final double size;
  final bool outline;
  const Seal({super.key, this.size = 40, this.outline = false});

  @override
  Widget build(BuildContext context) {
    final c = SudokuTheme.of(context);
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _SealPainter(c, outline)),
    );
  }
}

class _SealPainter extends CustomPainter {
  final InkColors c;
  final bool outline;
  _SealPainter(this.c, this.outline);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final line = Paint()
      ..color = outline ? c.sumi : c.onSumi
      ..strokeWidth = Tokens.strokeCell;
    if (outline) {
      canvas.drawRect(
        Rect.fromLTWH(0.75, 0.75, s - 1.5, s - 1.5),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = Tokens.strokeBox
          ..color = c.sumi,
      );
    } else {
      canvas.drawRect(Offset.zero & size, Paint()..color = c.sumi);
    }
    for (final k in [1, 2]) {
      final p = (s * k / 3).roundToDouble() + 0.5;
      canvas.drawLine(Offset(p, 0), Offset(p, s), line);
      canvas.drawLine(Offset(0, p), Offset(s, p), line);
    }
  }

  @override
  bool shouldRepaint(_SealPainter old) => old.c != c || old.outline != outline;
}

/// Figures in equal columns across the axis: two on either side, three with the middle on it.
class StatRow extends StatelessWidget {
  final List<(String term, String value)> items;
  final bool faded;

  /// Items whose value is a word (the level) and set in ui-body instead of numerals.
  final Set<int> words;
  const StatRow({super.key, required this.items, this.faded = false, this.words = const {}});

  @override
  Widget build(BuildContext context) {
    final c = SudokuTheme.of(context);
    return SizedBox(
      width: boardWidth,
      child: Row(
        children: [
          for (final (k, (term, value)) in items.indexed)
            Expanded(
              child: Semantics(
                label: '$term: $value',
                excludeSemantics: true,
                child: Column(
                  children: [
                    Text(term, style: inkStyle(InkType.uiLabel, c.usuzumi)),
                    const SizedBox(height: Tokens.space2),
                    SizedBox(
                      height: 24,
                      child: Center(
                        child: Text(
                          value,
                          style: inkStyle(
                            words.contains(k) ? InkType.uiBody : InkType.numerals,
                            faded ? c.usuzumi : c.sumi,
                            tabular: true,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Screen backdrop: kami paper under the safe area.
class Screen extends StatelessWidget {
  final Widget child;
  const Screen({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final c = SudokuTheme.of(context);
    return ColoredBox(
      color: c.kami,
      child: SafeArea(
        child: DefaultTextStyle(style: inkStyle(InkType.uiBody, c.sumi), child: child),
      ),
    );
  }
}
