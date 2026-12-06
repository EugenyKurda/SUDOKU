import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app.dart';
import '../game/game.dart';
import '../l10n/strings.dart';
import '../state.dart';
import '../ui/icons.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import 'game_screen.dart';
import 'new_game_screen.dart';
import 'settings_screen.dart';

/// The first screen. Phase 1 has no daily puzzle yet, so the seal stands where
/// the day's page will: one main button below it, then a new game by level.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Strings.of(context);
    final c = SudokuTheme.of(context);
    final settings = ref.watch(settingsProvider);
    final game = ref.watch(gameProvider);

    void openGame() => Navigator.of(context).push(fadeRoute((_) => const GameScreen()));
    void openNew([int? level]) => Navigator.of(context).push(fadeRoute((_) => NewGameScreen(level: level)));

    final Widget main;
    if (game != null && game.status == GameStatus.play) {
      main = InkButton('${t.carryOn} · ${clockText(game.clock)}', onTap: openGame);
    } else if (game != null && game.status == GameStatus.over) {
      main = InkButton(
        t.startOver,
        onTap: () {
          ref.read(gameProvider.notifier).restart();
          openGame();
        },
      );
    } else {
      main = InkButton(t.newGame, onTap: () => openNew());
    }

    return Screen(
      child: Column(
        children: [
          NavBar(
            center: MusicToggle(on: settings.music, onTap: ref.read(settingsProvider.notifier).toggleMusic),
            trailing: NavIcon(
              InkIcon.sliders,
              label: t.settings,
              onTap: () => Navigator.of(context).push(fadeRoute((_) => const SettingsScreen())),
            ),
          ),
          const Spacer(),
          const Seal(size: 114),
          const SizedBox(height: Tokens.space8),
          InkText(t.app, InkType.uiTitle, color: (c) => c.sumi),
          const SizedBox(height: Tokens.space2),
          InkText(t.tagline, InkType.uiBody, color: (c) => c.usuzumi),
          const SizedBox(height: Tokens.space8),
          main,
          const Spacer(),
          InkText(t.newGame, InkType.uiLabel, color: (c) => c.usuzumi),
          const SizedBox(height: Tokens.space2),
          SizedBox(
            width: boardWidth,
            child: Container(
              decoration: BoxDecoration(
                color: c.sen,
                border: Border.all(color: c.sen),
              ),
              child: Row(
                children: [
                  for (var level = 1; level <= 4; level++) ...[
                    if (level > 1) const SizedBox(width: Tokens.strokeCell),
                    Expanded(
                      child: Pressable(
                        onTap: () => openNew(level),
                        label: '${t.newGame}: ${t.levelName(level)}',
                        builder: (context, pressed) => AnimatedContainer(
                          duration: inkFade,
                          height: 56,
                          color: pressed ? c.kasumi : c.kami,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              LevelMarks(level: level, on: c.sumi, off: c.sen),
                              const SizedBox(height: Tokens.space1 + 2),
                              Text(t.levelName(level), style: inkStyle(InkType.uiBody, c.sumi)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: Tokens.space8),
        ],
      ),
    );
  }
}
