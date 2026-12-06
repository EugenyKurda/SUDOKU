#!/usr/bin/env node
// Self-check of the engine: every size and level, every rule of a puzzle.
//   node generator/check.js            all 16 sizes
//   node generator/check.js 9 16 26    only these
'use strict';
const Sudoku = require('./sudoku.js');

const NAMES = { 1: 'Лёгкий', 2: 'Средний', 3: 'Сложный', 4: 'Мастер' };
// what a level must need; on 4 × 4 nothing beyond singles exists, on 6 × 6 it is rare
const NEED = { 3: ['locked-candidates', 'naked-pair', 'hidden-pair'], 4: ['advanced'] };
const sizes = process.argv.length > 2 ? process.argv.slice(2).map(Number) : Sudoku.SIZES;
let failed = 0;

function fail(what, p) {
  failed++;
  console.log('  ОШИБКА ' + what + ': ' + p.size + ' × ' + p.size + ', уровень ' + p.level + ', seed ' + p.seed);
}

function check(p) {
  const n = p.size, N2 = n * n, [br, bc] = Sudoku.BOX[n];
  const g = Sudoku.decode(n, p.givens), s = Sudoku.decode(n, p.solution);
  // the solution is a full grid with every symbol once per row, column and box
  for (let u = 0; u < 3 * n; u++) {
    let seen = 0;
    for (let k = 0; k < n; k++) {
      const r = u < n ? u : u < 2 * n ? k : ((u - 2 * n) / (n / bc) | 0) * br + ((k / bc) | 0);
      const c = u < n ? k : u < 2 * n ? u - n : ((u - 2 * n) % (n / bc)) * bc + (k % bc);
      seen |= 1 << (s[r * n + c] - 1);
    }
    if (seen !== (1 << n) - 1) return fail('решение', p);
  }
  let clues = 0;
  for (let i = 0; i < N2; i++) {
    if (g[i] && g[i] !== s[i]) return fail('условие не совпадает с решением', p);
    if (!g[i] !== !g[N2 - 1 - i]) return fail('нет симметрии', p);
    if (g[i]) clues++;
  }
  if (clues !== p.clues) return fail('число подсказок', p);
  const res = Sudoku.solve(n, p.givens, 200000);
  if (res.count !== 1 || res.aborted || res.solution !== p.solution) return fail('решение не единственное', p);
  if (Sudoku.generate({ size: n, level: p.level, seed: p.seed }).givens !== p.givens) return fail('зерно не повторяет головоломку', p);
  return true;
}

console.log('поле    уровень   подсказки        время      приёмы');
for (const n of sizes) {
  const runs = n <= 16 ? 5 : 2;
  for (let level = 1; level <= 4; level++) {
    const clues = [], times = [], used = new Set();
    let short = 0;
    for (let k = 0; k < runs; k++) {
      const t0 = process.hrtime.bigint();
      const p = Sudoku.generate({ size: n, level });
      times.push(Number(process.hrtime.bigint() - t0) / 1e6);
      check(p);
      clues.push(p.clues);
      p.techniques.forEach((t) => used.add(t));
      if (NEED[level] && !p.techniques.some((t) => NEED[level].includes(t))) short++;
    }
    const lo = Math.min(...clues), hi = Math.max(...clues), share = Math.round((100 * (lo + hi)) / 2 / (n * n));
    const ms = Math.max(...times);
    console.log([
      (n + ' × ' + n).padEnd(8), NAMES[level].padEnd(9), ((lo === hi ? lo : lo + '–' + hi) + ' (' + share + '%)').padEnd(16),
      (ms < 1000 ? Math.round(ms) + ' мс' : (ms / 1000).toFixed(1).replace('.', ',') + ' с').padEnd(10),
      Sudoku.TECHNIQUES.filter((t) => used.has(t)).join(', ') + (short ? '  · проще уровня: ' + short + ' из ' + runs : ''),
    ].join(' '));
  }
}
console.log(failed ? 'Ошибок: ' + failed : 'Все головоломки прошли проверку: одно решение, симметрия, зерно.');
process.exitCode = failed ? 1 : 0;
