// Fresh puzzles for new games. Generation runs in a separate isolate: "Master"
// on the biggest boards takes about a second on a Mac and longer on a phone.
// A puzzle never repeats one already dealt, not even with its digits renamed:
// the fingerprint (SHA-256 of the canonical form) is checked against history.
import 'dart:convert';
import 'dart:isolate';

import 'package:crypto/crypto.dart';
import 'package:sudoku_engine/sudoku_engine.dart' as engine;

String fingerprintOf(int size, String givens) => sha256.convert(utf8.encode(engine.canonical(size, givens))).toString();

typedef Generator = Future<engine.Puzzle> Function(int size, int level);

Future<engine.Puzzle> generateInIsolate(int size, int level) =>
    Isolate.run(() => engine.generate(size: size, level: level));

class Dealt {
  final engine.Puzzle puzzle;
  final String fingerprint;
  const Dealt(this.puzzle, this.fingerprint);
}

class PuzzleSource {
  final Generator _generate;
  final Set<String> Function() _history;
  final Future<void> Function(String fingerprint) _remember;

  /// One puzzle kept ready for the last board and level, so the next game starts at once.
  final Map<(int, int), Future<engine.Puzzle>> _spare = {};

  PuzzleSource({
    required Set<String> Function() history,
    required Future<void> Function(String) remember,
    Generator generate = generateInIsolate,
  }) : _generate = generate,
       _history = history,
       _remember = remember;

  /// A puzzle not dealt before. After [maxTries] repeats (only 4 × 4 "Hard" and
  /// "Master" can run out: there are 92 of them) the last one is dealt anyway.
  Future<Dealt> deal(int size, int level, {int maxTries = 30}) async {
    final seen = _history();
    Dealt? last;
    for (var k = 0; k < maxTries; k++) {
      final p = await (_spare.remove((size, level)) ?? _generate(size, level));
      final fp = fingerprintOf(size, p.givens);
      last = Dealt(p, fp);
      if (!seen.contains(fp)) break;
    }
    await _remember(last!.fingerprint);
    prepare(size, level);
    return last;
  }

  /// Starts a spare puzzle in the background.
  void prepare(int size, int level) {
    _spare.putIfAbsent((size, level), () => _generate(size, level));
  }
}
