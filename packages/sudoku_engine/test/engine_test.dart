import 'package:sudoku_engine/sudoku_engine.dart';
import 'package:test/test.dart';

void main() {
  test('a generated puzzle has one solution, symmetric clues and matches its solution', () {
    for (final size in [4, 6, 9, 12, 16]) {
      for (final level in [1, 2, 3, 4]) {
        final p = generate(size: size, level: level);
        final n2 = size * size;
        final s = solve(size, p.givens);
        expect(s.count, 1, reason: '$size/$level');
        expect(s.solution, p.solution);
        for (var i = 0; i < n2; i++) {
          final given = p.givens[i] != '0';
          expect(given, p.givens[n2 - 1 - i] != '0', reason: 'symmetry');
          if (given) expect(p.givens[i], p.solution[i]);
        }
        expect(grade(size, p.givens), p.techniques);
      }
    }
  });

  test('the same seed gives the same puzzle', () {
    const seed = '0123456789abcdef0123456789abcdef';
    final a = generate(size: 9, level: 3, seed: seed);
    final b = generate(size: 9, level: 3, seed: seed);
    expect(a.givens, b.givens);
  });

  test('canonical ignores renamed digits', () {
    expect(
      canonical(4, '1200340000000000'),
      canonical(
        4,
        '3400120000000000'
            .replaceAll('3', '9')
            .replaceAll('1', '3')
            .replaceAll('9', '1')
            .replaceAll('4', '8')
            .replaceAll('2', '4')
            .replaceAll('8', '2'),
      ),
    );
    expect(canonical(4, '1020000000000000'), '4:1020000000000000');
    expect(canonical(4, '3040000000000000'), '4:1020000000000000');
  });

  test('solve finds no solution for a clash and two for an empty board', () {
    expect(solve(4, '1100000000000000').count, 0);
    expect(solve(4, '0000000000000000').count, 2);
  });

  test('bad input is refused', () {
    expect(() => generate(size: 7, level: 1), throwsArgumentError);
    expect(() => generate(size: 9, level: 5), throwsArgumentError);
    expect(() => decode(4, '12'), throwsArgumentError);
  });
}
