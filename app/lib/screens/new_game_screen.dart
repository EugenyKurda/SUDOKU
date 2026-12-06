import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sudoku_engine/sudoku_engine.dart' show sizes;

import '../app.dart';
import '../game/game.dart';
import '../l10n/strings.dart';
import '../state.dart';
import '../ui/icons.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import 'game_screen.dart';

/// Every game starts here: board, level, time (with a limit for a countdown)
/// and hints in one column; the button names the whole game.
class NewGameScreen extends ConsumerStatefulWidget {
  /// A level chosen on the home screen or passed from the final screen.
  final int? level;
  const NewGameScreen({super.key, this.level});

  @override
  ConsumerState<NewGameScreen> createState() => _NewGameScreenState();
}

class _NewGameScreenState extends ConsumerState<NewGameScreen> {
  late Rules draft;
  bool dealing = false;

  @override
  void initState() {
    super.initState();
    final last = ref.read(choiceProvider);
    draft = widget.level != null ? last.copyWith(level: widget.level) : last;
    // start on a spare puzzle while the player looks at the choice
    ref.read(puzzleSourceProvider).prepare(draft.size, draft.level);
  }

  void _change(Rules r) {
    setState(() => draft = r);
    ref.read(choiceProvider.notifier).update(r);
  }

  Future<void> _start() async {
    setState(() => dealing = true);
    await ref.read(gameProvider.notifier).startNew(draft);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(fadeRoute((_) => const GameScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final t = Strings.of(context);
    final settings = ref.watch(settingsProvider);
    ref.watch(gameProvider);
    final notifier = ref.read(gameProvider.notifier);
    final saved = notifier.savedNew;
    final open = saved != null && saved.isPlaying ? saved : null;

    Widget row(String label, Widget choice) => Padding(
      padding: const EdgeInsets.only(bottom: Tokens.space4),
      child: Column(
        children: [
          InkText(label, InkType.uiLabel, color: (c) => c.usuzumi),
          const SizedBox(height: Tokens.space2),
          choice,
        ],
      ),
    );

    return Screen(
      child: Column(
        children: [
          NavBar(
            leading: NavIcon(InkIcon.back, label: t.back, onTap: () => Navigator.of(context).pop()),
            center: MusicToggle(on: settings.music, onTap: ref.read(settingsProvider.notifier).toggleMusic),
          ),
          const SizedBox(height: Tokens.space2),
          InkText(t.newGame, InkType.uiTitle, color: (c) => c.sumi),
          const SizedBox(height: Tokens.space6),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: Tokens.space4),
              child: Column(
                children: [
                  row(
                    t.board,
                    Segmented<int>(
                      columns: 4,
                      value: draft.size,
                      options: [for (final n in sizes) SegOption(n, sizeLabel(n))],
                      onChanged: (n) => _change(draft.copyWith(size: n)),
                    ),
                  ),
                  row(
                    t.level,
                    Builder(
                      builder: (context) {
                        final c = SudokuTheme.of(context);
                        return Segmented<int>(
                          value: draft.level,
                          options: [
                            for (var l = 1; l <= 4; l++)
                              SegOption(
                                l,
                                t.levelName(l),
                                glyph: LevelMarks(
                                  level: l,
                                  on: draft.level == l ? c.onSumi : c.sumi,
                                  off: draft.level == l ? c.onSumi : c.sen,
                                ),
                              ),
                          ],
                          onChanged: (l) => _change(draft.copyWith(level: l)),
                        );
                      },
                    ),
                  ),
                  row(
                    t.time,
                    Segmented<TimerMode>(
                      value: draft.timer,
                      options: [
                        SegOption(TimerMode.up, t.stopwatch),
                        SegOption(TimerMode.down, t.countdown),
                        SegOption(TimerMode.off, t.noTimer),
                      ],
                      onChanged: (m) => _change(draft.copyWith(timer: m)),
                    ),
                  ),
                  if (draft.timer == TimerMode.down)
                    row(
                      t.limit,
                      Segmented<int>(
                        value: draft.limit,
                        options: [for (final m in Rules.limits) SegOption(m, t.minutes(m))],
                        onChanged: (m) => _change(draft.copyWith(limit: m)),
                      ),
                    ),
                  row(
                    t.hints,
                    Segmented<bool>(
                      value: draft.hints,
                      options: [SegOption(true, t.withHints), SegOption(false, t.noHints)],
                      onChanged: (h) => _change(draft.copyWith(hints: h)),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: Tokens.space4),
          // the new game left unfinished waits here, under its own button
          if (open != null) ...[
            InkButton(
              '${t.carryOn} · ${sizeLabel(open.size)} · ${clockText(open.clock)}',
              kind: ButtonKind.quiet,
              onTap: dealing
                  ? null
                  : () {
                      notifier.open(open);
                      Navigator.of(context).pushReplacement(fadeRoute((_) => const GameScreen()));
                    },
            ),
            const SizedBox(height: Tokens.space3),
          ],
          InkButton(
            dealing ? t.dealing : '${t.start} · ${sizeLabel(draft.size)} · ${t.levelName(draft.level)}',
            onTap: dealing ? null : _start,
          ),
          const SizedBox(height: Tokens.space6),
        ],
      ),
    );
  }
}
