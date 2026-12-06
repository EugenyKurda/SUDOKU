/// Sudoku engine for boards from 4 × 4 to 26 × 26: generation, solving and
/// grading. A pure-Dart port of `generator/sudoku.js` with the same results
/// for the same seed.
library;

export 'src/engine.dart'
    show sizes, boxes, techniqueNames, newSeed, generate, canonical, solve, grade, encode, decode, Puzzle, Solution;
