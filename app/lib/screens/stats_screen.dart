import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/stats.dart';
import '../l10n/strings.dart';
import '../state.dart';
import '../ui/calendar.dart';
import '../ui/icons.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';

/// Statistics on one axis: six figures, the daily puzzle's time over two weeks and the
/// four levels. No growth percentages, medals or coloured arrows: only numbers.
class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Strings.of(context);
    final c = SudokuTheme.of(context);
    final settings = ref.watch(settingsProvider);
    final s = ref.watch(statsProvider);
    final today = ref.watch(todayProvider);
    final games = ref.watch(dayGamesProvider);
    String time(int? v) => v == null ? '—' : clockText(v);

    final days = [
      for (var k = 13; k >= 0; k--)
        () {
          final d = today.add(-k), g = games[d.key];
          final label = t.lang == Lang.en
              ? '${t.shortMonths[d.month - 1]} ${d.day}'
              : '${d.day} ${t.shortMonths[d.month - 1]}';
          final st = dayState(d, today, g);
          return ChartDay(label, st, g?.elapsed);
        }(),
    ];

    return Screen(
      child: LayoutBuilder(
        builder: (context, box) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: box.maxHeight),
            child: IntrinsicHeight(
              child: Column(
                children: [
                  NavBar(
                    leading: NavIcon(InkIcon.back, label: t.back, onTap: () => Navigator.of(context).pop()),
                    center: MusicToggle(on: settings.music, onTap: ref.read(settingsProvider.notifier).toggleMusic),
                  ),
                  const SizedBox(height: Tokens.space2),
                  Semantics(header: true, child: InkText(t.stats, InkType.uiTitle, color: (c) => c.sumi)),
                  const Spacer(),
                  StatRow(
                    items: [(t.solved, '${s.solved}'), (t.streak, '${s.streak}'), (t.bestStreak, '${s.bestStreak}')],
                  ),
                  const SizedBox(height: Tokens.space6),
                  StatRow(items: [(t.best, time(s.best)), (t.average, time(s.average)), (t.noHints, '${s.noHints}%')]),
                  const Spacer(),
                  const SizedBox(height: Tokens.space6),
                  TimeChart(days: days, caption: t.chartCaption),
                  const Spacer(),
                  const SizedBox(height: Tokens.space6),
                  SizedBox(
                    width: boardWidth,
                    child: Row(
                      children: [
                        for (final l in s.levels)
                          Expanded(
                            child: Semantics(
                              container: true,
                              label: t.levelStat(
                                t.levelName(l.level),
                                l.solved,
                                l.best == null ? null : clockText(l.best!),
                              ),
                              excludeSemantics: true,
                              child: Column(
                                children: [
                                  LevelMarks(level: l.level, on: c.sumi, off: c.sen),
                                  const SizedBox(height: Tokens.space2),
                                  Text(t.levelName(l.level), style: inkStyle(InkType.uiBody, c.sumi)),
                                  const SizedBox(height: Tokens.space2),
                                  Text('${l.solved}', style: inkStyle(InkType.numerals, c.sumi, tabular: true)),
                                  const SizedBox(height: Tokens.space2),
                                  Text(time(l.best), style: inkStyle(InkType.uiLabel, c.usuzumi, tabular: true)),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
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
