import 'package:flutter_test/flutter_test.dart';
import 'package:sudoku/game/puzzle_source.dart';
import 'package:sudoku_engine/sudoku_engine.dart' as engine;

void main() {
  test('a dealt puzzle is new, remembered, and never repeats', () async {
    final history = <String>{};
    var calls = 0;
    // the first two calls give the same puzzle with digits renamed
    final a = engine.generate(size: 9, level: 1, seed: '0123456789abcdef0123456789abcdef');
    final renamed = a.givens
        .split('')
        .map(
          (ch) => ch == '1'
              ? '2'
              : ch == '2'
              ? '1'
              : ch,
        )
        .join();
    final b = engine.generate(size: 9, level: 1, seed: 'fedcba9876543210fedcba9876543210');
    final queue = [
      a,
      engine.Puzzle.fromJson({...a.toJson(), 'givens': renamed}),
      b,
    ];
    final source = PuzzleSource(
      history: () => history,
      remember: (fp) async => history.add(fp),
      generate: (size, level) async => queue[calls++ % queue.length],
    );
    final first = await source.deal(9, 1);
    expect(first.puzzle.givens, a.givens);
    final second = await source.deal(9, 1);
    expect(second.puzzle.givens, b.givens);
    expect(history.length, 2);
  });

  test('generation in an isolate works', () async {
    final p = await generateInIsolate(9, 2);
    expect(engine.solve(9, p.givens).count, 1);
  });
}
