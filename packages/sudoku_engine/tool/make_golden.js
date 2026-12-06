// Golden answers for the Dart port: the JS engine's puzzles for fixed seeds on
// every board and level. Run from the repo root:
//   node packages/sudoku_engine/tool/make_golden.js > packages/sudoku_engine/test/golden.json
'use strict';
const path = require('path');
const E = require(path.join(__dirname, '../../../generator/sudoku.js'));
const crypto = require('crypto');
const out = [];
for (const size of E.SIZES) for (const level of [1, 2, 3, 4]) {
  // two seeds per case, derived so they never change
  for (const k of [0, 1]) {
    const seed = crypto.createHash('md5').update(`golden:${size}:${level}:${k}`).digest('hex');
    const p = E.generate({ size, level, seed });
    out.push({ size, level, seed, givens: p.givens, solution: p.solution, clues: p.clues,
      techniques: p.techniques, canonical: E.canonical(size, p.givens) });
  }
}
process.stdout.write(JSON.stringify(out, null, 0).replace(/\},\{/g, '},\n{') + '\n');
