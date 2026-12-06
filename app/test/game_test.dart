import 'package:flutter_test/flutter_test.dart';
import 'package:sudoku/game/game.dart';

// A 4 × 4 puzzle with one solution: three cells open.
const solution = '1234341221434321';
const givens = '1230341221434321'; // cell 3 is open
const givens3 = '0234341221434320'; // cells 0 and 15 open

Game start({String g = givens3, Rules rules = const Rules(size: 4, level: 1)}) =>
    Game.start(id: 't', rules: rules, givens: g, solution: solution, fingerprint: 'f');

void main() {
  test('a game starts on the centre cell with three hints', () {
    final g = start();
    expect(g.selected, centreCell(4));
    expect(g.hints, 3);
    expect(g.status, GameStatus.play);
  });

  test('input is never checked; the game is solved when the board matches', () {
    var g = start().select(0).input(2);
    expect(g.entries[0], 2);
    expect(g.status, GameStatus.play);
    g = g.input(1).select(15).input(1);
    expect(g.status, GameStatus.solved);
  });

  test('a given cell takes no input', () {
    final g = start().select(1).input(4);
    expect(g.entries[1], 0);
  });

  test('notes toggle and leave the row, column and box when a digit is placed', () {
    var g = start(g: '0000341221434321').toggleNotes().select(1).input(1).input(4);
    expect(g.notes[1], [1, 4]);
    g = g.input(4);
    expect(g.notes[1], [1]);
    g = g.toggleNotes().select(0).input(1); // row 0, same box as cell 1
    expect(g.notes[1], isNull);
  });

  test('undo restores entries and notes; erase clears a cell', () {
    var g = start().select(0).input(3);
    g = g.erase();
    expect(g.entries[0], 0);
    g = g.undo();
    expect(g.entries[0], 3);
    g = g.undo();
    expect(g.entries[0], 0);
    expect(g.canUndo, isFalse);
  });

  test('a hint fills the selected cell, or the first wrong one, and counts down', () {
    var g = start().select(1).hint(); // a given: the first open cell instead
    expect(g.entries[0], 1);
    expect(g.selected, 0);
    expect(g.hints, 2);
    g = g.select(15).input(4).hint(); // a wrong digit gets the right one
    expect(g.entries[15], 1);
    expect(g.status, GameStatus.solved);
    expect(g.hintsUsed, 2);
  });

  test('a game without hints has no hint tool', () {
    final g = start(rules: const Rules(size: 4, level: 1, hints: false));
    expect(g.hints, isNull);
    expect(g.hint().entries, g.entries);
  });

  test('pause stops the clock and input; a countdown ends at zero', () {
    var g = start(rules: const Rules(size: 4, timer: TimerMode.down, limit: 10));
    g = g.tick().tick();
    expect(g.clock, 600 - 2);
    g = g.togglePause().tick().select(0).input(1);
    expect(g.elapsed, 2);
    expect(g.entries[0], 0);
    g = g.togglePause();
    for (var k = 0; k < 600; k++) {
      g = g.tick();
    }
    expect(g.status, GameStatus.over);
    expect(g.clock, 0);
  });

  test('restart keeps the puzzle and the rules', () {
    final g = start().select(0).input(1).tick().restart();
    expect(g.entries.every((v) => v == 0), isTrue);
    expect(g.elapsed, 0);
    expect(g.givens, start().givens);
  });

  test('a game survives storage', () {
    final g = start(g: '0000341221434321').toggleNotes().select(1).input(2).toggleNotes().select(0).input(1).tick();
    final back = Game.fromJson(g.toJson());
    expect(back.entries, g.entries);
    expect(back.notes, g.notes);
    expect(back.elapsed, 1);
    expect(back.history.length, g.history.length);
    expect(back.undo().entries[0], 0);
  });

  test('done symbols are the ones placed n times', () {
    final g = Game.start(id: 't', rules: const Rules(size: 4), givens: givens, solution: solution, fingerprint: 'f');
    expect(g.doneSymbols, {1, 2, 3});
  });
}
