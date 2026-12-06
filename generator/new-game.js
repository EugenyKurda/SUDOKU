#!/usr/bin/env node
// A new game with the new-game screen's settings: a fresh puzzle that never
// repeats one from the history, saved together with the game's rules.
//   node generator/new-game.js --size 9 --level 3 --timer down --limit 20 --hints off
'use strict';
const fs = require('fs');
const path = require('path');
const crypto = require('crypto');
const Sudoku = require('./sudoku.js');

const LEVEL_NAMES = { 1: 'Лёгкий', 2: 'Средний', 3: 'Сложный', 4: 'Мастер' };
const TIMERS = ['up', 'down', 'off'];
const LIMITS = [10, 20, 30, 60];
// the new-game screen opens on these
const DEFAULTS = { size: 9, level: 2, timer: 'up', limit: 20, hints: 'on', count: 1 };
// fresh puzzles to try before deciding every puzzle of this kind has been played
const ATTEMPTS = 1000;

const HELP = `Новая партия: свежая головоломка по настройкам экрана новой игры.

  node generator/new-game.js [настройки]

  --size 9         поле: ${Sudoku.SIZES.join(', ')}
  --level 2        уровень: 1 Лёгкий, 2 Средний, 3 Сложный, 4 Мастер
  --timer up       время: up — секундомер, down — на время, off — без времени
  --limit 20       лимит в минутах для --timer down: ${LIMITS.join(', ')}
  --hints on       подсказки: on или off
  --count 1        сколько партий сделать подряд
  --file путь      история партий, по умолчанию generator/games.json
  --seed 32hex     показать головоломку этого зерна, ничего не записывая
  --board          нарисовать поле в терминале

Партия печатается в stdout как JSON и дописывается в историю. Головоломка,
которая уже была (в том числе с переставленными цифрами), не выдаётся.
Коды выхода: 0 — готово, 1 — неверные настройки, 2 — новых головоломок
этого вида не осталось, 3 — историю не прочитать или не записать.`;

class Exit extends Error { constructor(code, message) { super(message); this.code = code; } }

function parse(argv) {
  const o = { ...DEFAULTS, file: path.join(__dirname, 'games.json'), seed: null, board: false };
  for (let k = 0; k < argv.length; k++) {
    let arg = argv[k], value = null;
    if (arg === '-h' || arg === '--help') { o.help = true; continue; }
    if (!arg.startsWith('--')) throw new Exit(1, 'непонятный аргумент: ' + arg);
    const eq = arg.indexOf('=');
    if (eq > 0) { value = arg.slice(eq + 1); arg = arg.slice(0, eq); }
    const key = arg.slice(2);
    if (key === 'board') { o.board = true; continue; }
    if (!['size', 'level', 'timer', 'limit', 'hints', 'count', 'file', 'seed'].includes(key)) throw new Exit(1, 'нет такой настройки: ' + arg);
    if (value === null) {
      if (k + 1 >= argv.length || argv[k + 1].startsWith('--')) throw new Exit(1, 'нет значения у ' + arg);
      value = argv[++k];
    }
    o[key] = value;
  }
  if (o.help) return o;
  const int = (v) => (/^\d+$/.test(String(v)) ? Number(v) : NaN);
  o.size = int(o.size); o.level = int(o.level); o.limit = int(o.limit); o.count = int(o.count);
  if (!Sudoku.SIZES.includes(o.size)) throw new Exit(1, '--size: одно из ' + Sudoku.SIZES.join(', '));
  if (!LEVEL_NAMES[o.level]) throw new Exit(1, '--level: 1, 2, 3 или 4');
  if (!TIMERS.includes(o.timer)) throw new Exit(1, '--timer: up, down или off');
  if (!LIMITS.includes(o.limit)) throw new Exit(1, '--limit: ' + LIMITS.join(', '));
  if (o.hints !== 'on' && o.hints !== 'off') throw new Exit(1, '--hints: on или off');
  if (!(o.count >= 1)) throw new Exit(1, '--count: целое от 1');
  if (o.seed !== null) {
    o.seed = String(o.seed).toLowerCase();
    if (!/^[0-9a-f]{32}$/.test(o.seed)) throw new Exit(1, '--seed: 32 шестнадцатеричных знака');
    if (o.count !== 1) throw new Exit(1, '--seed даёт одну головоломку: без --count');
  }
  o.file = path.resolve(o.file);
  return o;
}

// ---------- history ----------

function readHistory(file) {
  let text;
  try { text = fs.readFileSync(file, 'utf8'); }
  catch (e) {
    if (e.code === 'ENOENT') return { format: 'sudoku-games', version: 1, games: [] };
    throw new Exit(3, 'историю не прочитать: ' + file + ' (' + e.message + ')');
  }
  let db;
  try { db = JSON.parse(text); } catch (e) { throw new Exit(3, 'история повреждена, это не JSON: ' + file); }
  if (!db || !Array.isArray(db.games)) throw new Exit(3, 'в истории нет списка games: ' + file);
  return db;
}

// one game per line: the file stays readable and valid JSON
function writeHistory(file, db) {
  const head = { format: db.format || 'sudoku-games', version: db.version || 1 };
  const lines = Object.keys(head).map((k) => '  ' + JSON.stringify(k) + ': ' + JSON.stringify(head[k]) + ',');
  const games = db.games.map((g) => '    ' + JSON.stringify(g)).join(',\n');
  const text = '{\n' + lines.join('\n') + '\n  "games": [' + (games ? '\n' + games + '\n  ' : '') + ']\n}\n';
  const tmp = file + '.' + process.pid + '.tmp';
  try {
    fs.mkdirSync(path.dirname(file), { recursive: true });
    fs.writeFileSync(tmp, text);
    fs.renameSync(tmp, file);
  } catch (e) {
    try { fs.unlinkSync(tmp); } catch (_) { /* nothing to clean */ }
    throw new Exit(3, 'историю не записать: ' + file + ' (' + e.message + ')');
  }
}

// a lock file, so two runs at once cannot lose each other's game
function withLock(file, fn) {
  const lock = file + '.lock', start = Date.now(), pause = new Int32Array(new SharedArrayBuffer(4));
  fs.mkdirSync(path.dirname(file), { recursive: true });
  for (;;) {
    try { fs.closeSync(fs.openSync(lock, 'wx')); break; }
    catch (e) {
      if (e.code !== 'EEXIST') throw new Exit(3, 'историю не заблокировать: ' + lock + ' (' + e.message + ')');
      try { if (Date.now() - fs.statSync(lock).mtimeMs > 30000) fs.unlinkSync(lock); } catch (_) { /* gone already */ }
      if (Date.now() - start > 20000) throw new Exit(3, 'история занята другим запуском: ' + lock);
      Atomics.wait(pause, 0, 0, 50);
    }
  }
  try { return fn(); } finally { try { fs.unlinkSync(lock); } catch (_) { /* gone already */ } }
}

function fingerprint(size, givens) {
  return crypto.createHash('sha256').update(Sudoku.canonical(size, givens)).digest('hex');
}

// ---------- games ----------

function record(o, p) {
  return {
    id: crypto.randomUUID(),
    createdAt: new Date().toISOString(),
    size: p.size,
    box: p.box,
    level: p.level,
    timer: o.timer,
    limit: o.timer === 'down' ? o.limit : null,
    hints: o.hints,
    givens: p.givens,
    solution: p.solution,
    clues: p.clues,
    techniques: p.techniques,
    seed: p.seed,
    fingerprint: fingerprint(p.size, p.givens),
  };
}

function newGame(o, known) {
  for (let attempt = 0; attempt < ATTEMPTS; attempt++) {
    const p = Sudoku.generate({ size: o.size, level: o.level, seed: crypto.randomBytes(16).toString('hex') });
    const fp = fingerprint(p.size, p.givens);
    if (known.has(fp)) continue;
    const game = record(o, p);
    const saved = withLock(o.file, () => {
      const db = readHistory(o.file);
      if (db.games.some((g) => g.fingerprint === fp)) return null;
      db.games.push(game);
      writeHistory(o.file, db);
      return db.games.length;
    });
    known.add(fp);
    if (saved) return { game, total: saved };
  }
  throw new Exit(2, 'новых головоломок не осталось: ' + o.size + ' × ' + o.size + ', ' + LEVEL_NAMES[o.level] +
    ' — все, что нашлись за ' + ATTEMPTS + ' попыток, уже были');
}

function board(size, givens) {
  const [br, bc] = Sudoku.BOX[size], rows = [];
  const sym = (ch) => (ch === '0' ? '·' : size > 9 ? String.fromCharCode(64 + parseInt(ch, 36)) : ch);
  for (let r = 0; r < size; r++) {
    if (r && r % br === 0) {
      const parts = [];
      for (let s = 0; s < size / bc; s++) parts.push('-'.repeat(bc * 2 - 1));
      rows.push(parts.join('-+-'));
    }
    const cells = [];
    for (let c = 0; c < size; c++) cells.push((c && c % bc === 0 ? '| ' : '') + sym(givens[r * size + c]));
    rows.push(cells.join(' '));
  }
  return rows.join('\n');
}

// indented JSON with short arrays on one line: "box": [3, 3]
function pretty(value) {
  return JSON.stringify(value, null, 2).replace(/\[\s+([^[\]{}]*?)\s+\]/g, (m, inner) => '[' + inner.split(/,\s+/).join(', ') + ']');
}

function shortPath(file) {
  const rel = path.relative(process.cwd(), file);
  return rel && !rel.startsWith('..') && !path.isAbsolute(rel) ? rel : file;
}

function main() {
  const o = parse(process.argv.slice(2));
  if (o.help) { console.log(HELP); return; }
  const tell = (text) => { if (process.stderr.isTTY || o.board) process.stderr.write(text + '\n'); };

  if (o.seed) {
    const p = Sudoku.generate({ size: o.size, level: o.level, seed: o.seed });
    const game = record(o, p);
    delete game.id; delete game.createdAt;
    if (o.board) process.stderr.write(board(p.size, p.givens) + '\n');
    process.stdout.write(pretty(game) + '\n');
    return;
  }

  const known = new Set(readHistory(o.file).games.map((g) => g.fingerprint));
  const made = [];
  for (let k = 0; k < o.count; k++) {
    const t0 = Date.now(), { game, total } = newGame(o, known);
    made.push(game);
    if (o.board) process.stderr.write(board(game.size, game.givens) + '\n');
    tell(game.size + ' × ' + game.size + ' · ' + LEVEL_NAMES[game.level] + ' · ' + game.clues + ' из ' + game.size * game.size +
      ' · ' + ((Date.now() - t0) / 1000).toFixed(1).replace('.', ',') + ' с → ' + shortPath(o.file) + ', партий: ' + total);
  }
  process.stdout.write(pretty(o.count === 1 ? made[0] : made) + '\n');
}

try { main(); }
catch (e) {
  if (!(e instanceof Exit)) throw e;
  process.stderr.write(e.message + '\n');
  process.exitCode = e.code;
}
