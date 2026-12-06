import 'dart:convert';
import 'dart:io';

import 'package:sudoku_engine/sudoku_engine.dart';
import 'package:test/test.dart';

/// The JS engine's answers for fixed seeds (tool/make_golden.js). The Dart port
/// must give the same puzzle byte for byte on every board and level.
void main() {
  final cases = (jsonDecode(File('test/golden.json').readAsStringSync()) as List).cast<Map<String, dynamic>>();

  for (final c in cases) {
    final size = c['size'] as int, level = c['level'] as int, seed = c['seed'] as String;
    test('$size × $size, level $level, seed $seed', () {
      final p = generate(size: size, level: level, seed: seed);
      expect(p.givens, c['givens']);
      expect(p.solution, c['solution']);
      expect(p.clues, c['clues']);
      expect(p.techniques, c['techniques']);
      expect(canonical(size, p.givens), c['canonical']);
    });
  }
}
