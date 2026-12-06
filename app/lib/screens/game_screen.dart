import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app.dart';
import '../game/game.dart';
import '../l10n/strings.dart';
import '../state.dart';
import '../ui/board.dart';
import '../ui/controls.dart';
import '../ui/icons.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import 'heading.dart';
import 'over_screen.dart';
import 'solved_screen.dart';

/// The game: header, board, tools and keys on one vertical axis, for any board
/// from 4 × 4 to 26 × 26. The clock runs only while this screen is open, the
/// app is in front and the game is not paused.
class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({super.key});

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> with WidgetsBindingObserver {
  Timer? _clock;
  final FocusNode _focus = FocusNode(debugLabel: 'game');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && (ModalRoute.of(context)?.isCurrent ?? false)) ref.read(gameProvider.notifier).tick();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _clock?.cancel();
    _focus.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // leaving the app pauses the game: the clock never runs while nobody looks
    if (state != AppLifecycleState.resumed) ref.read(gameProvider.notifier).pause();
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent e) {
    if (e is! KeyDownEvent && e is! KeyRepeatEvent) return KeyEventResult.ignored;
    final g = ref.read(gameProvider);
    if (g == null) return KeyEventResult.ignored;
    final n = ref.read(gameProvider.notifier), k = e.logicalKey, size = g.size;
    final sel = g.selected ?? centreCell(size);
    void move(int dr, int dc) {
      final r = (sel ~/ size + dr).clamp(0, size - 1), c = (sel % size + dc).clamp(0, size - 1);
      n.select(r * size + c);
    }

    final hw = HardwareKeyboard.instance;
    if ((hw.isMetaPressed || hw.isControlPressed) && k == LogicalKeyboardKey.keyZ) {
      n.undo();
    } else if (k == LogicalKeyboardKey.arrowUp) {
      move(-1, 0);
    } else if (k == LogicalKeyboardKey.arrowDown) {
      move(1, 0);
    } else if (k == LogicalKeyboardKey.arrowLeft) {
      move(0, -1);
    } else if (k == LogicalKeyboardKey.arrowRight) {
      move(0, 1);
    } else if (k == LogicalKeyboardKey.backspace ||
        k == LogicalKeyboardKey.delete ||
        (size <= 9 && k == LogicalKeyboardKey.digit0)) {
      n.erase();
    } else if (k == LogicalKeyboardKey.space || (size <= 9 && k == LogicalKeyboardKey.keyN)) {
      n.toggleNotes();
    } else {
      final ch = e.character?.toUpperCase();
      if (ch == null || ch.length != 1) return KeyEventResult.ignored;
      final code = ch.codeUnitAt(0);
      final d = size <= 9 ? code - 48 : code - 64; // 1–9, or A–Z from 10 × 10
      if (d < 1 || d > size) return KeyEventResult.ignored;
      n.input(d);
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<Game?>(gameProvider, (prev, next) {
      if (next == null || prev?.status == next.status) return;
      if (next.status == GameStatus.solved) {
        Navigator.of(context).pushReplacement(fadeRoute((_) => const SolvedScreen()));
      } else if (next.status == GameStatus.over) {
        Navigator.of(context).pushReplacement(fadeRoute((_) => const OverScreen()));
      }
    });
    final g = ref.watch(gameProvider);
    final settings = ref.watch(settingsProvider);
    final t = Strings.of(context);
    if (g == null) return const Screen(child: SizedBox.expand());
    final n = ref.read(gameProvider.notifier);
    final large = g.size >= 10;
    final gap = large ? Tokens.space4 : Tokens.space6;
    final playing = g.isPlaying;
    final head = headingOf(g, t, ref.watch(todayProvider));

    final timeTerm = switch (g.rules.timer) {
      TimerMode.up => (t.time, clockText(g.clock)),
      TimerMode.down => (t.timeLeft, clockText(g.clock)),
      TimerMode.off => (t.board, sizeLabel(g.size)),
    };

    final data = BoardData(size: g.size, givens: g.givens, entries: g.entries, notes: g.notes, selected: g.selected);

    return Screen(
      child: Focus(
        focusNode: _focus,
        autofocus: true,
        onKeyEvent: _onKey,
        child: LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight),
              child: IntrinsicHeight(
                child: Column(
                  children: [
                    NavBar(
                      leading: NavIcon(InkIcon.back, label: t.back, onTap: () => Navigator.of(context).pop()),
                      center: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          MusicToggle(on: settings.music, onTap: ref.read(settingsProvider.notifier).toggleMusic),
                          if (g.size >= 12) ...[
                            const SizedBox(width: Tokens.space2),
                            NavIcon(InkIcon.loupe, label: t.loupe, on: g.loupe, onTap: g.paused ? null : n.toggleLoupe),
                          ],
                        ],
                      ),
                      trailing: NavIcon(
                        g.paused ? InkIcon.play : InkIcon.pause,
                        label: g.paused ? t.resume : t.pause,
                        onTap: playing ? n.togglePause : null,
                      ),
                    ),
                    const SizedBox(height: Tokens.space2),
                    InkText(head.title, InkType.uiTitle, color: (c) => c.sumi),
                    const SizedBox(height: 2),
                    InkText(head.sub, InkType.uiLabel, color: (c) => c.usuzumi),
                    SizedBox(height: gap),
                    StatRow(
                      items: [(t.level, t.levelName(g.rules.level)), timeTerm],
                      faded: g.paused,
                      words: const {0},
                    ),
                    SizedBox(height: gap),
                    if (g.loupe && !g.paused)
                      _Loupe(data: data, onSelect: n.select)
                    else
                      BoardView(data: data, hidden: g.paused, onSelect: n.select),
                    const Spacer(),
                    SizedBox(height: gap),
                    ToolBar(
                      canUndo: g.canUndo,
                      notes: g.notesMode,
                      hints: g.hints,
                      enabled: playing && !g.paused,
                      onUndo: n.undo,
                      onErase: n.erase,
                      onNotes: n.toggleNotes,
                      onHint: n.hint,
                    ),
                    SizedBox(height: gap),
                    NumberPad(size: g.size, done: g.doneSymbols, onInput: playing && !g.paused ? n.input : null),
                    const SizedBox(height: Tokens.space4),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The loupe: the same board in the classic 38px cell behind a 9 × 9 window.
/// The window opens on the selected cell and pans with a finger.
class _Loupe extends StatefulWidget {
  final BoardData data;
  final ValueChanged<int> onSelect;
  const _Loupe({required this.data, required this.onSelect});

  @override
  State<_Loupe> createState() => _LoupeState();
}

class _LoupeState extends State<_Loupe> {
  final _view = TransformationController();

  @override
  void initState() {
    super.initState();
    _centre();
  }

  void _centre() {
    final n = widget.data.size, sel = widget.data.selected ?? centreCell(n);
    final full = n * Tokens.cell, win = boardWidth;
    double at(int k) => (k * Tokens.cell + Tokens.cell / 2 - win / 2).clamp(0.0, math.max(0.0, full - win));
    _view.value = Matrix4.translationValues(-at(sel % n), -at(sel ~/ n), 0);
  }

  @override
  void dispose() {
    _view.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = SudokuTheme.of(context);
    return SizedBox.square(
      dimension: boardWidth + 2 * frameGap,
      child: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _FramePainter(c))),
          Positioned(
            left: frameGap,
            top: frameGap,
            width: boardWidth,
            height: boardWidth,
            child: ClipRect(
              child: InteractiveViewer(
                transformationController: _view,
                constrained: false,
                scaleEnabled: false,
                panEnabled: true,
                child: BoardView(data: widget.data, cell: Tokens.cell, doubleFrame: false, onSelect: widget.onSelect),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FramePainter extends CustomPainter {
  final InkColors c;
  _FramePainter(this.c);

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..color = c.sumi;
    canvas.drawRect(Rect.fromLTWH(0.5, 0.5, size.width - 1, size.height - 1), p..strokeWidth = Tokens.strokeCell);
    canvas.drawRect(
      Rect.fromLTWH(frameGap - 0.75, frameGap - 0.75, boardWidth + 1.5, boardWidth + 1.5),
      p..strokeWidth = Tokens.strokeBox,
    );
  }

  @override
  bool shouldRepaint(_FramePainter old) => old.c != c;
}
