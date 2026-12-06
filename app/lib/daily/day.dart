// The daily puzzle: one 9 × 9 puzzle a day, the same for every player and
// made on the phone, without a network. The date is the seed: SHA-256 of
// "sudoku-daily-v1:2026-12-06" gives the engine's 128-bit seed, so a day's
// puzzle is the same on any phone and any day it is opened from the archive.
import 'dart:convert';
import 'dart:isolate';

import 'package:crypto/crypto.dart';
import 'package:sudoku_engine/sudoku_engine.dart' as engine;

import '../game/game.dart';

/// A calendar day in the player's own time zone, without a time.
class Day implements Comparable<Day> {
  final int year, month, day; // month 1–12
  const Day(this.year, this.month, this.day);

  factory Day.of(DateTime t) => Day(t.year, t.month, t.day);

  /// "2026-12-06"; null when the text is not a day.
  static Day? parse(String? s) {
    final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(s ?? '');
    if (m == null) return null;
    return Day(int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!));
  }

  DateTime get _utc => DateTime.utc(year, month, day);

  String get key =>
      '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';

  /// 0 for Monday … 6 for Sunday: weeks start on Monday.
  int get weekday => _utc.weekday - 1;

  Day add(int days) => Day.of(_utc.add(Duration(days: days)));

  /// Whole days from [other] to this one.
  int since(Day other) => _utc.difference(other._utc).inDays;

  static int daysInMonth(int year, int month) => DateTime.utc(year, month + 1, 0).day;

  @override
  int compareTo(Day o) => key.compareTo(o.key);
  bool operator <(Day o) => compareTo(o) < 0;
  bool operator >(Day o) => compareTo(o) > 0;
  bool operator <=(Day o) => compareTo(o) <= 0;

  @override
  bool operator ==(Object other) => other is Day && other.key == key;
  @override
  int get hashCode => key.hashCode;
  @override
  String toString() => key;
}

/// The first day in the archive.
const dailyEpoch = Day(2026, 1, 1);

/// A week has a rhythm: easy on Monday, deepest on Sunday.
int dailyLevel(Day d) => const [1, 2, 2, 3, 2, 3, 4][d.weekday];

/// The daily puzzle plays by one set of rules: 9 × 9, the stopwatch, with hints.
Rules dailyRules(Day d) => Rules(size: 9, level: dailyLevel(d), timer: TimerMode.up, hints: true);

String dailySeed(Day d) => sha256.convert(utf8.encode('sudoku-daily-v1:${d.key}')).toString().substring(0, 32);

typedef DailyGenerator = Future<engine.Puzzle> Function(Day d);

/// Generation runs in its own isolate: "Master" can take a moment on a phone.
Future<engine.Puzzle> dailyPuzzle(Day d) {
  final seed = dailySeed(d), level = dailyLevel(d);
  return Isolate.run(() => engine.generate(size: 9, level: level, seed: seed));
}
