import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app.dart';
import '../daily/day.dart';
import '../daily/seasons.dart';
import '../game/game.dart';
import '../l10n/strings.dart';
import '../state.dart';
import '../ui/calendar.dart';
import '../ui/icons.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import 'calendar_screen.dart';
import 'game_screen.dart';
import 'new_game_screen.dart';
import 'settings_screen.dart';
import 'solved_screen.dart';
import 'stats_screen.dart';
import 'tutorial_screen.dart';

/// The first screen, top to bottom: the bar, the sections, today's page, one main
/// button, a new game by level and the record. The page stands in the visual centre.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _dealing = false;

  @override
  void initState() {
    super.initState();
    // the tutorial opens by itself once, at the first start
    if (!ref.read(tutorialSeenProvider)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).push(fadeRoute((_) => const TutorialScreen()));
      });
    }
  }

  Future<void> _playToday(Day today) async {
    final kept = ref.read(dayGamesProvider)[today.key];
    final nav = Navigator.of(context);
    if (kept == null) setState(() => _dealing = true);
    final g = await ref.read(gameProvider.notifier).openDay(today);
    if (!mounted) return;
    setState(() => _dealing = false);
    nav.push(fadeRoute((_) => g.status == GameStatus.solved ? const SolvedScreen() : const GameScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final t = Strings.of(context);
    final c = SudokuTheme.of(context);
    final settings = ref.watch(settingsProvider);
    final today = ref.watch(todayProvider);
    final day = ref.watch(dayGamesProvider)[today.key];
    final stats = ref.watch(statsProvider);
    final nav = Navigator.of(context);

    void openNew([int? level]) => nav.push(fadeRoute((_) => NewGameScreen(level: level)));

    final Widget main;
    if (_dealing) {
      main = InkButton(t.dealing);
    } else if (day == null) {
      main = InkButton(t.start, onTap: () => _playToday(today));
    } else if (day.status == GameStatus.solved) {
      main = InkButton(
        '${t.solved} · ${clockText(day.elapsed)}',
        kind: ButtonKind.quiet,
        onTap: () => _playToday(today),
      );
    } else {
      main = InkButton('${t.carryOn} · ${clockText(day.clock)}', onTap: () => _playToday(today));
    }

    Widget tab(String label, VoidCallback onTap) => Expanded(
      child: Pressable(
        onTap: onTap,
        label: label,
        builder: (context, pressed) => AnimatedContainer(
          duration: inkFade,
          height: 44,
          color: pressed ? c.kasumi : const Color(0x00000000),
          alignment: Alignment.center,
          child: Text(label, style: inkStyle(InkType.uiLabel, pressed ? c.sumi : c.usuzumi)),
        ),
      ),
    );

    return Screen(
      child: LayoutBuilder(
        builder: (context, box) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: box.maxHeight),
            child: IntrinsicHeight(
              child: Column(
                children: [
                  NavBar(
                    leading: NavIcon(
                      InkIcon.calendar,
                      label: t.archive,
                      onTap: () => nav.push(fadeRoute((_) => const CalendarScreen())),
                    ),
                    center: MusicToggle(on: settings.music, onTap: ref.read(settingsProvider.notifier).toggleMusic),
                    trailing: NavIcon(
                      InkIcon.sliders,
                      label: t.settings,
                      onTap: () => nav.push(fadeRoute((_) => const SettingsScreen())),
                    ),
                  ),
                  const SizedBox(height: Tokens.space2),
                  Semantics(header: true, child: InkText(t.app, InkType.uiTitle, color: (c) => c.sumi)),
                  const SizedBox(height: Tokens.space4),
                  Semantics(
                    container: true,
                    label: t.sections,
                    child: Container(
                      width: boardWidth,
                      decoration: BoxDecoration(
                        border: Border.symmetric(
                          horizontal: BorderSide(color: c.sen, width: Tokens.strokeCell),
                        ),
                      ),
                      child: IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            tab(t.stats, () => nav.push(fadeRoute((_) => const StatsScreen()))),
                            Container(width: Tokens.strokeCell, color: c.sen),
                            tab(t.tutorial, () => nav.push(fadeRoute((_) => const TutorialScreen()))),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  const SizedBox(height: Tokens.space4),
                  InkText('${t.daily} · ${t.levelName(dailyLevel(today))}', InkType.uiLabel, color: (c) => c.usuzumi),
                  const SizedBox(height: Tokens.space2),
                  DayCard(day: today, season: seasonOf(today, t.lang)),
                  const SizedBox(height: Tokens.space4),
                  main,
                  const SizedBox(height: Tokens.space4),
                  const Spacer(),
                  InkText(t.newGame, InkType.uiLabel, color: (c) => c.usuzumi),
                  const SizedBox(height: Tokens.space2),
                  SizedBox(
                    width: boardWidth,
                    child: Row(
                      children: [
                        for (var level = 1; level <= 4; level++)
                          Expanded(
                            child: Pressable(
                              onTap: () => openNew(level),
                              label: '${t.newGame}: ${t.levelName(level)}',
                              builder: (context, pressed) => AnimatedContainer(
                                duration: inkFade,
                                padding: const EdgeInsets.symmetric(vertical: Tokens.space2),
                                color: pressed ? c.kasumi : const Color(0x00000000),
                                child: Column(
                                  children: [
                                    LevelMarks(level: level, on: c.sumi, off: c.sen),
                                    const SizedBox(height: Tokens.space2),
                                    Text(t.levelName(level), style: inkStyle(InkType.uiBody, c.sumi)),
                                  ],
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: Tokens.space6),
                  StatRow(
                    items: [
                      (t.streak, '${stats.streak}'),
                      (t.solved, '${stats.solved}'),
                      (t.best, stats.best == null ? '—' : clockText(stats.best!)),
                    ],
                  ),
                  const SizedBox(height: Tokens.space6),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
