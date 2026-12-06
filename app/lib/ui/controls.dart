// Under the board: four tools in equal columns, then the keys.
import 'package:flutter/widgets.dart';

import '../l10n/strings.dart';
import 'icons.dart';
import 'theme.dart';
import 'widgets.dart';

/// Undo, Erase, Notes, Hint — three when the game has no hints. Notes on = inversion.
class ToolBar extends StatelessWidget {
  final bool canUndo;
  final bool notes;

  /// Hints left; 0 dims the tool, null removes it.
  final int? hints;
  final bool enabled;
  final VoidCallback onUndo, onErase, onNotes, onHint;

  const ToolBar({
    super.key,
    required this.canUndo,
    required this.notes,
    required this.hints,
    required this.onUndo,
    required this.onErase,
    required this.onNotes,
    required this.onHint,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final t = Strings.of(context);
    return SizedBox(
      width: boardWidth,
      child: Semantics(
        container: true,
        label: t.tools,
        child: Row(
          children: [
            _Tool(InkIcon.undo, t.undo, onTap: enabled && canUndo ? onUndo : null),
            _Tool(InkIcon.erase, t.erase, onTap: enabled ? onErase : null),
            _Tool(InkIcon.pencil, t.notes, on: notes, onTap: enabled ? onNotes : null),
            if (hints != null) _Tool(InkIcon.hint, t.hintLeft(hints!), onTap: enabled && hints! > 0 ? onHint : null),
          ],
        ),
      ),
    );
  }
}

class _Tool extends StatelessWidget {
  final InkIcon icon;
  final String label;
  final bool on;
  final VoidCallback? onTap;
  const _Tool(this.icon, this.label, {this.on = false, this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = SudokuTheme.of(context);
    final enabled = onTap != null;
    return Expanded(
      child: Pressable(
        onTap: onTap,
        label: label,
        selected: icon == InkIcon.pencil ? on : null,
        builder: (context, pressed) => Column(
          children: [
            AnimatedContainer(
              duration: inkFade,
              curve: inkCurve,
              width: 40,
              height: 40,
              color: on ? c.sumi : (pressed ? c.kasumi : const Color(0x00000000)),
              alignment: Alignment.center,
              child: InkIconView(icon, color: !enabled ? c.sen : (on ? c.onSumi : c.sumi)),
            ),
            const SizedBox(height: Tokens.space1),
            Text(
              label,
              maxLines: 1,
              softWrap: false,
              style: inkStyle(InkType.uiLabel, !enabled ? c.sen : (on ? c.sumi : c.usuzumi)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Rows of the keypad: up to nine keys under the columns, more in symmetric rows.
List<int> padRows(int n) {
  if (n <= 9) return [n];
  final rows = (n / 9).ceil(), base = n ~/ rows, extra = n % rows;
  if (rows == 2) return [base + extra, base];
  if (extra == 1) return [base, base + 1, base];
  if (extra == 2) return [base + 1, base, base + 1];
  return [base, base, base];
}

/// Symbol keys. Symbols placed n times fade to sen and stop.
class NumberPad extends StatelessWidget {
  final int size;
  final Set<int> done;
  final ValueChanged<int>? onInput;

  /// A key shown pressed in: the tutorial's answer.
  final int? active;
  const NumberPad({super.key, required this.size, required this.done, this.onInput, this.active});

  @override
  Widget build(BuildContext context) {
    final c = SudokuTheme.of(context);
    final t = Strings.of(context);
    final rows = padRows(size);
    final per = rows.reduce((a, b) => a > b ? a : b);
    final keyWidth = boardWidth / per;
    final keyHeight = switch (rows.length) {
      1 => 54.0,
      2 => 48.0,
      _ => 42.0,
    };
    var next = 1;
    return SizedBox(
      width: boardWidth,
      child: Column(
        children: [
          for (final count in rows)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var k = 0; k < count; k++)
                  () {
                    final d = next++;
                    final isDone = done.contains(d);
                    final on = d == active;
                    final s = symbol(d, size);
                    return Pressable(
                      onTap: isDone || onInput == null ? null : () => onInput!(d),
                      label: isDone ? t.allPlaced(s) : s,
                      builder: (context, pressed) => AnimatedContainer(
                        duration: const Duration(milliseconds: 120),
                        curve: inkCurve,
                        width: keyWidth,
                        height: keyHeight,
                        color: on ? c.sumi : (pressed ? c.kage : const Color(0x00000000)),
                        alignment: Alignment.center,
                        child: Text(
                          s,
                          style: inkStyle(InkType.digitGiven, on ? c.onSumi : (isDone ? c.sen : c.sumi), tabular: true),
                        ),
                      ),
                    );
                  }(),
              ],
            ),
        ],
      ),
    );
  }
}
