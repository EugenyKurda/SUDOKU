// The board: any size from 4 × 4 to 26 × 26 on one width, drawn by a single
// CustomPainter (676 cells on 26 × 26 would be too many widgets). Double frame,
// boxes thicker than cells, one type size for the whole board. Highlight grows
// in three steps: kasumi for the row, column and box of the selected cell,
// kage for cells with the same symbol, sumi for the selected cell itself.
// Input is never checked: a wrong digit looks the same as a right one.
import 'dart:math' as math;

import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:sudoku_engine/sudoku_engine.dart' show boxes;

import '../l10n/strings.dart';
import 'theme.dart';

class BoardData {
  final int size;
  final List<int> givens;
  final List<int> entries;
  final Map<int, List<int>> notes;
  final int? selected;
  const BoardData({
    required this.size,
    required this.givens,
    required this.entries,
    this.notes = const {},
    this.selected,
  });

  int valueAt(int i) => givens[i] != 0 ? givens[i] : entries[i];
}

/// What the haze shows around the selected cell; the tutorial narrows it to one unit.
enum BoardFocus { all, row, col, box }

/// Outer line of the double frame sits this far outside the board.
const double frameGap = 5;

class BoardView extends StatelessWidget {
  final BoardData data;

  /// Side of one cell; by default the board fills 9 × cell.
  final double? cell;
  final ValueChanged<int>? onSelect;
  final bool hidden;
  final bool highlight;

  /// Draw the outer line of the double frame (off inside the loupe window).
  final bool doubleFrame;
  final BoardFocus focus;

  const BoardView({
    super.key,
    required this.data,
    this.cell,
    this.onSelect,
    this.hidden = false,
    this.highlight = true,
    this.doubleFrame = true,
    this.focus = BoardFocus.all,
  });

  @override
  Widget build(BuildContext context) {
    final c = SudokuTheme.of(context);
    final t = Strings.of(context);
    final cs = cell ?? boardWidth / data.size;
    final side = cs * data.size;
    final pad = doubleFrame ? frameGap : 0.0;
    final board = CustomPaint(
      size: Size.square(side + 2 * pad),
      painter: BoardPainter(
        data: data,
        colors: c,
        strings: t,
        cell: cs,
        inset: pad,
        hidden: hidden,
        highlight: highlight,
        doubleFrame: doubleFrame,
        focus: focus,
        onSelect: hidden ? null : onSelect,
      ),
    );
    if (onSelect == null || hidden) return board;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (d) {
        final p = d.localPosition - Offset(pad, pad);
        if (p.dx < 0 || p.dy < 0 || p.dx >= side || p.dy >= side) return;
        final r = (p.dy / cs).floor().clamp(0, data.size - 1), col = (p.dx / cs).floor().clamp(0, data.size - 1);
        onSelect!(r * data.size + col);
      },
      child: board,
    );
  }
}

/// Type size from the cell: 26/38 of it, calmer on 4, 6 and 8.
double digitScale(int n) => switch (n) {
  4 => 46 / 85.5,
  6 => 34 / 57,
  8 => 28 / 42.75,
  _ => 26 / 38,
};

/// Notes sit in a near-square grid: 2 × 2 for 4, 3 × 3 for 9, 4 × 4 for 16, 6 × 5 for 26.
(int cols, int rows) noteGrid(int n) {
  final cols = math.sqrt(n).ceil();
  return (cols, (n / cols).ceil());
}

class BoardPainter extends CustomPainter {
  final BoardData data;
  final InkColors colors;
  final Strings strings;
  final double cell;
  final double inset;
  final bool hidden;
  final bool highlight;
  final bool doubleFrame;
  final BoardFocus focus;
  final ValueChanged<int>? onSelect;

  BoardPainter({
    required this.data,
    required this.colors,
    required this.strings,
    required this.cell,
    required this.inset,
    required this.hidden,
    required this.highlight,
    required this.doubleFrame,
    this.focus = BoardFocus.all,
    this.onSelect,
  });

  int get n => data.size;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors, cs = cell, side = cs * n;
    final box = boxes[n]!, br = box[0], bc = box[1];
    canvas.save();
    canvas.translate(inset, inset);
    canvas.drawRect(Rect.fromLTWH(0, 0, side, side), Paint()..color = c.kamiBan);

    final sel = data.selected;
    final showSel = highlight && !hidden && sel != null;
    if (showSel) {
      final sr = sel ~/ n, sc = sel % n, sv = data.valueAt(sel);
      final related = Paint()..color = c.kasumi, same = Paint()..color = c.kage;
      for (var i = 0; i < n * n; i++) {
        if (i == sel) continue;
        final r = i ~/ n, col = i % n;
        final v = data.valueAt(i);
        Paint? p;
        if (sv != 0 && v == sv) {
          p = same;
        } else if (switch (focus) {
          BoardFocus.row => r == sr,
          BoardFocus.col => col == sc,
          BoardFocus.box => r ~/ br == sr ~/ br && col ~/ bc == sc ~/ bc,
          BoardFocus.all => r == sr || col == sc || (r ~/ br == sr ~/ br && col ~/ bc == sc ~/ bc),
        }) {
          p = related;
        }
        if (p != null) canvas.drawRect(Rect.fromLTWH(col * cs, r * cs, cs, cs), p);
      }
      canvas.drawRect(Rect.fromLTWH(sc * cs, sr * cs, cs, cs), Paint()..color = c.sumi);
    }

    // cell lines (sen, 1px), then box lines and the frame (sumi, 1.5px)
    final thin = Paint()
      ..color = c.sen
      ..strokeWidth = Tokens.strokeCell;
    final thick = Paint()
      ..color = c.sumi
      ..strokeWidth = Tokens.strokeBox;
    for (var k = 1; k < n && !hidden; k++) {
      final p = k * cs;
      if (k % bc != 0) canvas.drawLine(Offset(p, 0), Offset(p, side), thin);
      if (k % br != 0) canvas.drawLine(Offset(0, p), Offset(side, p), thin);
    }
    for (var k = 1; k < n && !hidden; k++) {
      final p = k * cs;
      if (k % bc == 0) canvas.drawLine(Offset(p, 0), Offset(p, side), thick);
      if (k % br == 0) canvas.drawLine(Offset(0, p), Offset(side, p), thick);
    }

    if (hidden) {
      final tp = _text(strings.hiddenPaused, inkStyle(InkType.uiBody, c.usuzumi));
      tp.paint(canvas, Offset((side - tp.width) / 2, (side - tp.height) / 2));
    } else {
      _paintSymbols(canvas, showSel ? sel : null);
    }

    final frame = Paint()
      ..style = PaintingStyle.stroke
      ..color = c.sumi;
    canvas.drawRect(Rect.fromLTWH(0, 0, side, side), frame..strokeWidth = Tokens.strokeBox);
    canvas.restore();
    if (doubleFrame) {
      canvas.drawRect(
        Rect.fromLTWH(0.5, 0.5, size.width - 1, size.height - 1),
        Paint()
          ..style = PaintingStyle.stroke
          ..color = c.sumi
          ..strokeWidth = Tokens.strokeCell,
      );
    }
  }

  void _paintSymbols(Canvas canvas, int? sel) {
    final c = colors, cs = cell;
    final fontSize = cs * digitScale(n);
    final cache = <String, TextPainter>{};
    TextPainter glyph(String s, bool given, Color color) => cache.putIfAbsent('$s|$given|${color.toARGB32()}', () {
      return _text(
        s,
        inkStyle(
          given ? InkType.digitGiven : InkType.digitEntered,
          color,
          fontSize: fontSize,
          lineHeight: cs,
          tabular: true,
        ),
      );
    });
    final (cols, rows) = noteGrid(n);
    final noteArea = cs * 30 / 38;
    final noteSize = math.min(noteArea / cols, 16.0);
    final noteCache = <String, TextPainter>{};

    for (var i = 0; i < n * n; i++) {
      final r = i ~/ n, col = i % n;
      final x = col * cs, y = r * cs;
      final isSel = i == sel;
      final given = data.givens[i] != 0;
      final v = data.valueAt(i);
      if (v != 0) {
        final color = isSel ? c.onSumi : (given ? c.sumi : c.enpitsu);
        final tp = glyph(symbol(v, n), given, color);
        tp.paint(canvas, Offset(x + (cs - tp.width) / 2, y + (cs - tp.height) / 2));
        continue;
      }
      final marks = data.notes[i];
      if (marks == null || marks.isEmpty) continue;
      final ox = x + (cs - noteArea) / 2, oy = y + (cs - noteArea) / 2;
      final cw = noteArea / cols, ch = noteArea / rows;
      final color = isSel ? c.onSumi : c.usuzumi;
      for (final m in marks) {
        final tp = noteCache.putIfAbsent('$m|${color.toARGB32()}', () {
          return _text(
            symbol(m, n),
            inkStyle(InkType.digitNote, color, fontSize: noteSize, lineHeight: noteSize, tabular: true),
          );
        });
        final mc = (m - 1) % cols, mr = (m - 1) ~/ cols;
        tp.paint(canvas, Offset(ox + mc * cw + (cw - tp.width) / 2, oy + mr * ch + (ch - tp.height) / 2));
      }
    }
  }

  TextPainter _text(String s, TextStyle style) => TextPainter(
    text: TextSpan(text: s, style: style),
    textDirection: TextDirection.ltr,
  )..layout();

  /// Each cell is a button for the screen reader: "Row 5, column 2: 2, given".
  @override
  SemanticsBuilderCallback get semanticsBuilder => (Size size) {
    if (hidden) {
      return [
        CustomPainterSemantics(
          rect: Offset.zero & size,
          properties: SemanticsProperties(label: strings.hiddenPaused, textDirection: TextDirection.ltr),
        ),
      ];
    }
    return [
      for (var i = 0; i < n * n; i++)
        CustomPainterSemantics(
          key: ValueKey(i),
          rect: Rect.fromLTWH(inset + (i % n) * cell, inset + (i ~/ n) * cell, cell, cell),
          properties: SemanticsProperties(
            button: true,
            selected: i == data.selected,
            label: _cellLabel(i),
            textDirection: TextDirection.ltr,
            onTap: onSelect == null ? null : () => onSelect!(i),
          ),
        ),
    ];
  };

  String _cellLabel(int i) {
    final t = strings, v = data.valueAt(i);
    final where = t.rowCol(i ~/ n + 1, i % n + 1);
    if (v != 0) return '$where: ${symbol(v, n)}${data.givens[i] != 0 ? ', ${t.given}' : ''}';
    final marks = data.notes[i];
    if (marks != null && marks.isNotEmpty) return '$where: ${t.marks} ${marks.map((m) => symbol(m, n)).join(' ')}';
    return '$where: ${t.empty}';
  }

  @override
  bool shouldRepaint(BoardPainter old) =>
      old.data != data ||
      old.colors != colors ||
      old.cell != cell ||
      old.hidden != hidden ||
      old.highlight != highlight ||
      old.focus != focus ||
      old.strings.lang != strings.lang;

  @override
  bool shouldRebuildSemantics(BoardPainter oldDelegate) => shouldRepaint(oldDelegate);
}
