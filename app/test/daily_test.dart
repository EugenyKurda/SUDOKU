import 'package:flutter_test/flutter_test.dart';
import 'package:sudoku/daily/day.dart';
import 'package:sudoku/daily/seasons.dart';
import 'package:sudoku/data/stats.dart';
import 'package:sudoku/l10n/strings.dart';

void main() {
  test('days count, compare and know their weekday', () {
    const d = Day(2026, 12, 4);
    expect(d.key, '2026-12-04');
    expect(d.weekday, 4); // Friday
    expect(d.add(28), const Day(2027, 1, 1));
    expect(const Day(2027, 1, 1).since(d), 28);
    expect(Day.parse('2026-02-29'), isNotNull);
    expect(Day.parse('nope'), isNull);
    expect(Day.daysInMonth(2028, 2), 29);
    expect(d < d.add(1), isTrue);
  });

  test('a day has one seed, its own', () {
    const d = Day(2026, 12, 6);
    expect(dailySeed(d), dailySeed(const Day(2026, 12, 6)));
    expect(dailySeed(d), isNot(dailySeed(d.add(1))));
    expect(dailySeed(d), matches(RegExp(r'^[0-9a-f]{32}$')));
  });

  test('the daily puzzle is the same on every phone', () async {
    const d = Day(2026, 12, 6);
    final a = await dailyPuzzle(d), b = await dailyPuzzle(d);
    expect(a.givens, b.givens);
    expect(a.level, dailyLevel(d));
    expect((await dailyPuzzle(d.add(1))).givens, isNot(a.givens));
  });

  test('the week has a rhythm: easy on Monday, Master on Sunday', () {
    expect(dailyLevel(const Day(2026, 12, 7)), 1);
    expect(dailyLevel(const Day(2026, 12, 13)), 4);
  });

  test('72 seasons, five days or so each, in order', () {
    expect(microseasons, hasLength(72));
    expect(seasonOf(const Day(2026, 12, 4), Lang.ru), 'Желтеют мандарины');
    expect(seasonOf(const Day(2026, 12, 4), Lang.en), 'Mandarins turn yellow');
    expect(seasonOf(const Day(2026, 1, 1), Lang.ru), 'Под снегом прорастает пшеница');
    expect(seasonOf(const Day(2026, 12, 31), Lang.ru), 'Олени сбрасывают рога');
    for (var i = 1; i < microseasons.length; i++) {
      final a = microseasons[i - 1], b = microseasons[i];
      final gap = Day(2026, b.$1, b.$2).since(Day(2026, a.$1, a.$2));
      expect(gap, inInclusiveRange(4, 6), reason: b.$3);
    }
  });

  group('the record', () {
    final at = DateTime.utc(2026, 12, 6);
    Finished f(int level, int? s, {int? hints, int size = 9}) =>
        Finished(size: size, level: level, seconds: s, hints: hints, at: at);

    test('a streak counts days solved on their day, up to today or yesterday', () {
      const today = Day(2026, 12, 6);
      final days = {'2026-12-01', '2026-12-02', '2026-12-03', '2026-12-04', '2026-12-05'};
      var s = Stats.from(const [], days, today);
      expect(s.streak, 5); // today still open
      s = Stats.from(const [], {...days, '2026-12-06'}, today);
      expect(s.streak, 6);
      s = Stats.from(const [], {'2026-12-01', '2026-12-02', '2026-12-04'}, today);
      expect(s.streak, 0);
      expect(s.bestStreak, 2);
    });

    test('best, average, levels and games without hints', () {
      final s = Stats.from(
        [f(1, 300, hints: 0), f(1, 200, hints: 2), f(3, 700), f(2, null, hints: 0), f(1, 50, size: 4)],
        const {},
        const Day(2026, 12, 6),
      );
      expect(s.solved, 5);
      expect(s.best, 200);
      expect(s.average, 400);
      expect(s.noHints, 80);
      expect(s.levels[0].solved, 2);
      expect(s.levels[0].best, 200);
      expect(s.levels[1].solved, 1);
      expect(s.levels[1].best, isNull);
      expect(s.levels[3].solved, 0);
    });

    test('a day knows its state', () {
      const today = Day(2026, 12, 6);
      expect(dayState(today.add(1), today, null), DayState.future);
      expect(dayState(today, today, null), DayState.open);
      expect(dayState(today.add(-1), today, null), DayState.missed);
      expect(dayState(const Day(2025, 12, 31), today, null), DayState.closed);
    });
  });
}
