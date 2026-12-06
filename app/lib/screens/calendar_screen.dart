import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app.dart';
import '../daily/day.dart';
import '../daily/seasons.dart';
import '../data/stats.dart';
import '../game/game.dart';
import '../l10n/strings.dart';
import '../state.dart';
import '../ui/calendar.dart';
import '../ui/icons.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import 'game_screen.dart';
import 'solved_screen.dart';

/// The archive of daily puzzles: the month on the board's lines, the chosen day and one
/// button under it. Archive solutions count as solved but do not extend the streak.
class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  late int year, month;
  int? selected;
  bool dealing = false;

  @override
  void initState() {
    super.initState();
    final today = ref.read(todayProvider);
    year = today.year;
    month = today.month;
    selected = today.day;
  }

  void _turn(int by) {
    final today = ref.read(todayProvider);
    var m = month + by, y = year;
    if (m < 1) {
      m = 12;
      y--;
    } else if (m > 12) {
      m = 1;
      y++;
    }
    setState(() {
      year = y;
      month = m;
      selected = y == today.year && m == today.month ? today.day : Day.daysInMonth(y, m);
    });
  }

  Future<void> _play(Day d, Game? kept) async {
    final nav = Navigator.of(context);
    final notifier = ref.read(gameProvider.notifier);
    if (kept != null && kept.status == GameStatus.solved) {
      notifier.open(kept);
      nav.push(fadeRoute((_) => const SolvedScreen()));
      return;
    }
    if (kept == null) setState(() => dealing = true);
    await notifier.openDay(d);
    if (!mounted) return;
    setState(() => dealing = false);
    nav.push(fadeRoute((_) => const GameScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final t = Strings.of(context);
    final settings = ref.watch(settingsProvider);
    final today = ref.watch(todayProvider);
    final games = ref.watch(dayGamesProvider);
    DayState stateOf(int d) {
      final day = Day(year, month, d);
      return dayState(day, today, games[day.key]);
    }

    final canPrev = year > dailyEpoch.year || (year == dailyEpoch.year && month > dailyEpoch.month);
    final canNext = year < today.year || (year == today.year && month < today.month);
    final sel = selected;
    final day = sel == null ? null : Day(year, month, sel);
    final kept = day == null ? null : games[day.key];
    final state = sel == null ? null : stateOf(sel);

    Widget? info;
    if (day != null && state != null) {
      final status = switch (state) {
        DayState.solved => '${t.solved} · ${clockText(kept!.elapsed)}',
        DayState.progress => '${t.started} · ${clockText(kept!.elapsed)}',
        DayState.missed => t.notSolvedDay,
        DayState.future => t.opens(day.day, day.month),
        DayState.open || DayState.closed => '',
      };
      final Widget button = switch (state) {
        _ when dealing => InkButton(t.dealing),
        DayState.solved => InkButton(t.view, kind: ButtonKind.quiet, onTap: () => _play(day, kept)),
        DayState.progress => InkButton(t.carryOn, onTap: () => _play(day, kept)),
        DayState.missed || DayState.open => InkButton(t.solve, onTap: () => _play(day, kept)),
        DayState.future || DayState.closed => InkButton(t.solve),
      };
      info = Column(
        children: [
          InkText(
            '${t.weekdays[day.weekday]}, ${t.dayMonth(day.day, day.month)}',
            InkType.uiTitle,
            color: (c) => c.sumi,
          ),
          const SizedBox(height: Tokens.space1),
          InkText(seasonOf(day, t.lang), InkType.uiBody, color: (c) => c.usuzumi),
          const SizedBox(height: Tokens.space2),
          InkText(status, InkType.uiLabel, color: (c) => c.usuzumi),
          const SizedBox(height: Tokens.space4),
          button,
        ],
      );
    }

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
                  Semantics(header: true, child: InkText(t.archive, InkType.uiTitle, color: (c) => c.sumi)),
                  const Spacer(),
                  SizedBox(
                    width: boardWidth,
                    child: Row(
                      children: [
                        NavIcon(InkIcon.back, label: t.prevMonth, onTap: canPrev ? () => _turn(-1) : null),
                        Expanded(child: InkText('${t.months[month - 1]} $year', InkType.uiTitle, color: (c) => c.sumi)),
                        NavIcon(InkIcon.forward, label: t.nextMonth, onTap: canNext ? () => _turn(1) : null),
                      ],
                    ),
                  ),
                  const SizedBox(height: Tokens.space3),
                  MonthGrid(
                    year: year,
                    month: month,
                    stateOf: stateOf,
                    today: year == today.year && month == today.month ? today.day : null,
                    selected: sel,
                    onSelect: (d) => setState(() => selected = d),
                  ),
                  const Spacer(),
                  const SizedBox(height: Tokens.space6),
                  ?info,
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
