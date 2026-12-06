import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app.dart';
import '../game/game.dart';
import '../l10n/strings.dart';
import '../state.dart';
import '../ui/board.dart';
import '../ui/icons.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import 'heading.dart';
import 'new_game_screen.dart';

/// The final screen: the solid seal, "Solved", the solved board, two figures and
/// one button. No animation and no confetti: the end is quiet.
class SolvedScreen extends ConsumerWidget {
  const SolvedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final g = ref.watch(gameProvider);
    final settings = ref.watch(settingsProvider);
    final t = Strings.of(context);
    if (g == null) return const Screen(child: SizedBox.expand());
    final used = g.hintsUsed;
    return Screen(
      child: Column(
        children: [
          NavBar(
            leading: NavIcon(InkIcon.back, label: t.back, onTap: () => Navigator.of(context).pop()),
            center: MusicToggle(on: settings.music, onTap: ref.read(settingsProvider.notifier).toggleMusic),
          ),
          const Spacer(),
          const Seal(size: 40),
          const SizedBox(height: Tokens.space4),
          Semantics(
            header: true,
            label: t.puzzleSolved,
            excludeSemantics: true,
            child: InkText(t.solved, InkType.headingDisplay, color: (c) => c.sumi),
          ),
          const SizedBox(height: Tokens.space2),
          InkText(headingOf(g, t, ref.watch(todayProvider)).caption, InkType.uiLabel, color: (c) => c.usuzumi),
          const SizedBox(height: Tokens.space6),
          Semantics(
            label: t.solvedBoard,
            child: BoardView(
              data: BoardData(size: g.size, givens: g.givens, entries: g.entries),
              highlight: false,
            ),
          ),
          const SizedBox(height: Tokens.space6),
          StatRow(
            items: [
              g.rules.timer == TimerMode.off ? (t.board, sizeLabel(g.size)) : (t.time, clockText(g.elapsed)),
              (t.hints, used == null ? '—' : '$used'),
            ],
          ),
          const Spacer(),
          InkButton(
            t.newGame,
            onTap: () => Navigator.of(context).pushReplacement(fadeRoute((_) => NewGameScreen(level: g.rules.level))),
          ),
          const SizedBox(height: Tokens.space6),
        ],
      ),
    );
  }
}
