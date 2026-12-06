// The player's record: every solved game, and the days whose puzzle was solved
// on its own day. Figures are counted from these on the phone; nothing is sent.
import '../daily/day.dart';
import '../game/game.dart';

/// One solved game, as the record keeps it.
class Finished {
  final int size;
  final int level;

  /// Seconds played; null for a game without a timer.
  final int? seconds;

  /// Hints used; null for a game without hints.
  final int? hints;

  /// The daily puzzle's date, or null for a new game.
  final String? day;
  final DateTime at;

  const Finished({required this.size, required this.level, this.seconds, this.hints, this.day, required this.at});

  factory Finished.of(Game g, DateTime at) => Finished(
    size: g.size,
    level: g.rules.level,
    seconds: g.rules.timer == TimerMode.off ? null : g.elapsed,
    hints: g.hintsUsed,
    day: g.day,
    at: at,
  );

  Map<String, Object?> toJson() => {
    's': size,
    'l': level,
    if (seconds != null) 't': seconds,
    if (hints != null) 'h': hints,
    if (day != null) 'd': day,
    'at': at.toIso8601String(),
  };

  factory Finished.fromJson(Map<String, Object?> j) => Finished(
    size: j['s'] as int,
    level: j['l'] as int,
    seconds: j['t'] as int?,
    hints: j['h'] as int?,
    day: j['d'] as String?,
    at: DateTime.tryParse(j['at'] as String? ?? '') ?? DateTime.utc(2026),
  );
}

class LevelStat {
  final int level;
  final int solved;
  final int? best;
  const LevelStat(this.level, this.solved, this.best);
}

/// The figures on the home screen and the statistics screen.
class Stats {
  final int solved;

  /// Days in a row whose puzzle was solved on its day; today may still be open.
  final int streak;
  final int bestStreak;

  /// Best and average time on 9 × 9 with a timer; null before the first one.
  final int? best;
  final int? average;

  /// Share of solved games without a hint, 0–100.
  final int noHints;

  /// 9 × 9 games by level.
  final List<LevelStat> levels;

  const Stats({
    required this.solved,
    required this.streak,
    required this.bestStreak,
    required this.best,
    required this.average,
    required this.noHints,
    required this.levels,
  });

  factory Stats.from(List<Finished> log, Set<String> onTime, Day today) {
    final timed = [
      for (final f in log)
        if (f.size == 9 && f.seconds != null) f,
    ];
    int? minOf(Iterable<Finished> fs) => fs.isEmpty ? null : fs.map((f) => f.seconds!).reduce((a, b) => a < b ? a : b);

    // the streak runs up to today, or up to yesterday while today is still open
    var streak = 0;
    var d = onTime.contains(today.key) ? today : today.add(-1);
    while (onTime.contains(d.key)) {
      streak++;
      d = d.add(-1);
    }
    var bestStreak = 0, run = 0;
    Day? prev;
    for (final day in (onTime.map(Day.parse).whereType<Day>().toList()..sort())) {
      run = prev != null && day.since(prev) == 1 ? run + 1 : 1;
      if (run > bestStreak) bestStreak = run;
      prev = day;
    }

    final clean = log.where((f) => f.hints == null || f.hints == 0).length;
    return Stats(
      solved: log.length,
      streak: streak,
      bestStreak: bestStreak,
      best: minOf(timed),
      average: timed.isEmpty ? null : (timed.fold<int>(0, (s, f) => s + f.seconds!) / timed.length).round(),
      noHints: log.isEmpty ? 0 : (clean * 100 / log.length).round(),
      levels: [
        for (var l = 1; l <= 4; l++)
          LevelStat(l, log.where((f) => f.size == 9 && f.level == l).length, minOf(timed.where((f) => f.level == l))),
      ],
    );
  }
}

enum DayState { solved, progress, open, missed, future, closed }

/// The state of a day in the archive and on the chart. [open]: today, not started yet;
/// [closed]: before the archive begins.
DayState dayState(Day d, Day today, Game? g) {
  if (d > today) return DayState.future;
  if (d < dailyEpoch) return DayState.closed;
  if (g == null) return d == today ? DayState.open : DayState.missed;
  return g.status == GameStatus.solved ? DayState.solved : DayState.progress;
}
