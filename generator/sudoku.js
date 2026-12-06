// Sudoku engine: puzzles for every board from 4 × 4 to 26 × 26.
// Exactly one solution, clues symmetric under a 180° turn, and the level is
// set by the techniques a solver needs. No dependencies: it runs in Node, in a
// browser and in a JS mobile runtime. Cells use the design system's format:
// one base-36 character per cell, 1–9 then a–q for 10–26, 0 = empty.
(function (root, factory) {
  if (typeof module === 'object' && module.exports) module.exports = factory();
  else root.SudokuEngine = factory();
})(typeof globalThis !== 'undefined' ? globalThis : this, function () {
  'use strict';

  const SIZES = [4, 6, 8, 9, 10, 12, 14, 15, 16, 18, 20, 21, 22, 24, 25, 26];
  // rows × columns of one box
  const BOX = { 4: [2, 2], 6: [2, 3], 8: [2, 4], 9: [3, 3], 10: [2, 5], 12: [3, 4], 14: [2, 7], 15: [3, 5],
    16: [4, 4], 18: [3, 6], 20: [4, 5], 21: [3, 7], 22: [2, 11], 24: [4, 6], 25: [5, 5], 26: [2, 13] };

  // Techniques, simplest first. The solver always takes the simplest step
  // available and starts over from the top after each one.
  const HIDDEN = 1, NAKED = 2, LOCKED = 4, NPAIR = 8, HPAIR = 16, ADVANCED = 32;
  const SINGLES = HIDDEN | NAKED, BASIC = SINGLES | LOCKED | NPAIR | HPAIR;
  const TECHNIQUES = [[HIDDEN, 'hidden-single'], [NAKED, 'naked-single'], [LOCKED, 'locked-candidates'],
    [NPAIR, 'naked-pair'], [HPAIR, 'hidden-pair'], [ADVANCED, 'advanced']];

  // allow — what the solver may use while clues are taken away;
  // keep — the share of cells that stays filled at least;
  // margin — and at least this share above the fewest clues the techniques allow;
  // beyond — then take away more pairs while the solution stays unique,
  //          which the allowed techniques can no longer finish;
  // need — what the finished puzzle must require. A miss is retried on fresh
  //        grids, then the puzzle with the hardest technique is kept.
  const LEVELS = {
    1: { allow: HIDDEN, keep: 0.52, margin: 0.10, need: 0 },
    2: { allow: SINGLES, keep: 0.40, need: 0 },
    3: { allow: BASIC, keep: 0, need: LOCKED | NPAIR | HPAIR },
    4: { allow: BASIC, keep: 0, beyond: true, need: ADVANCED },
  };

  // ---------- randomness: sfc32 with a 128-bit seed (32 hex digits) ----------

  function newSeed() {
    const w = new Uint32Array(4), cr = typeof globalThis !== 'undefined' ? globalThis.crypto : null;
    if (cr && cr.getRandomValues) cr.getRandomValues(w);
    else for (let k = 0; k < 4; k++) w[k] = (Math.random() * 4294967296) >>> 0;
    return Array.from(w, (x) => x.toString(16).padStart(8, '0')).join('');
  }

  function rng(seed) {
    if (!/^[0-9a-f]{32}$/.test(seed)) throw new Error('seed: 32 hex digits');
    let a = parseInt(seed.slice(0, 8), 16), b = parseInt(seed.slice(8, 16), 16);
    let c = parseInt(seed.slice(16, 24), 16), d = parseInt(seed.slice(24, 32), 16);
    const next = function () {
      a |= 0; b |= 0; c |= 0; d |= 0;
      const t = (((a + b) | 0) + d) | 0;
      d = (d + 1) | 0;
      a = b ^ (b >>> 9);
      b = (c + (c << 3)) | 0;
      c = (c << 21) | (c >>> 11);
      c = (c + t) | 0;
      return (t >>> 0) / 4294967296;
    };
    for (let k = 0; k < 16; k++) next();
    return next;
  }

  function shuffle(a, R) {
    for (let i = a.length - 1; i > 0; i--) { const j = Math.floor(R() * (i + 1)); const t = a[i]; a[i] = a[j]; a[j] = t; }
    return a;
  }
  function range(k) { const a = []; for (let i = 0; i < k; i++) a.push(i); return a; }
  function popcount(x) { x = x - ((x >>> 1) & 0x55555555); x = (x & 0x33333333) + ((x >>> 2) & 0x33333333); return (((x + (x >>> 4)) & 0x0F0F0F0F) * 0x01010101) >>> 24; }
  function low(x) { return 31 - Math.clz32(x & -x); }
  function two(x) { const y = x & (x - 1); return y !== 0 && (y & (y - 1)) === 0; }

  // ---------- board geometry ----------

  const geoCache = {};
  function geometry(n) {
    if (geoCache[n]) return geoCache[n];
    if (!BOX[n]) throw new Error('size: one of ' + SIZES.join(', '));
    const br = BOX[n][0], bc = BOX[n][1], N2 = n * n, stacks = n / bc, bands = n / br;
    const units = [], unitsOf = [], unitCells = new Int32Array(3 * N2), fill = new Int32Array(3 * n);
    for (let u = 0; u < 3 * n; u++) units.push([]);
    for (let i = 0; i < N2; i++) {
      const r = (i / n) | 0, c = i % n, b = ((r / br) | 0) * stacks + ((c / bc) | 0);
      const us = [r, n + c, 2 * n + b];
      unitsOf.push(us);
      for (const u of us) { units[u].push(i); unitCells[u * n + fill[u]++] = i; }
    }
    const peerStart = new Int32Array(N2 + 1), list = [];
    for (let i = 0; i < N2; i++) {
      const seen = new Set();
      for (const u of unitsOf[i]) for (const j of units[u]) if (j !== i) seen.add(j);
      peerStart[i] = list.length;
      for (const j of seen) list.push(j);
    }
    peerStart[N2] = list.length;
    return (geoCache[n] = { n, N2, br, bc, stacks, bands, full: (1 << n) - 1, units, unitsOf, unitCells,
      peerStart, peers: Int32Array.from(list) });
  }

  // ---------- logic solver ----------
  // Runs the allowed techniques, simplest first. done: the grid is full, or
  // every cell in `watch` is filled. Every step is a sound deduction, so a
  // finished run proves the solution is unique; `grid` keeps what was placed.

  function logic(G, vals, allow, watch) {
    const { n, N2, br, bc, stacks, bands, full } = G, U = G.unitCells, PS = G.peerStart, P = G.peers;
    const g = new Uint8Array(N2), cand = new Int32Array(N2);
    let empty = 0, used = 0;
    for (let i = 0; i < N2; i++) { g[i] = vals[i]; if (!vals[i]) { cand[i] = full; empty++; } }
    for (let i = 0; i < N2; i++) if (g[i]) {
      const m = ~(1 << (g[i] - 1));
      for (let k = PS[i]; k < PS[i + 1]; k++) cand[P[k]] &= m;
    }
    function place(i, d) {
      g[i] = d; cand[i] = 0; empty--;
      const m = ~(1 << (d - 1));
      for (let k = PS[i]; k < PS[i + 1]; k++) cand[P[k]] &= m;
    }
    function watched() {
      if (!watch) return false;
      for (let k = 0; k < watch.length; k++) if (!g[watch[k]]) return false;
      return true;
    }
    // a digit with one place left in a row, column or box
    function hidden() {
      let placed = 0;
      for (let u = 0; u < 3 * n; u++) {
        const base = u * n;
        let once = 0, twice = 0, have = 0;
        for (let k = 0; k < n; k++) {
          const c = U[base + k], m = cand[c];
          twice |= once & m; once |= m;
          if (g[c]) have |= 1 << (g[c] - 1);
        }
        if ((once | have) !== full) return -1;
        let single = once & ~twice;
        while (single) {
          const bit = single & -single; single ^= bit;
          for (let k = 0; k < n; k++) {
            const c = U[base + k];
            if (cand[c] & bit) { place(c, low(bit) + 1); placed++; break; }
          }
        }
      }
      return placed;
    }
    // a cell with one digit left
    function naked() {
      let placed = 0;
      for (let i = 0; i < N2; i++) if (!g[i]) {
        const c = cand[i];
        if (!c) return -1;
        if (!(c & (c - 1))) { place(i, low(c) + 1); placed++; }
      }
      return placed;
    }
    function strike(i, mask) { if (cand[i] & mask) { cand[i] &= ~mask; return true; } return false; }
    // pointing and claiming: a digit locked into the crossing of a box and a line
    const RS = new Int32Array(n * stacks), CS = new Int32Array(n * bands);
    function locked() {
      let changed = false;
      for (let r = 0; r < n; r++) for (let s = 0; s < stacks; s++) {
        let m = 0; const b0 = r * n + s * bc;
        for (let j = 0; j < bc; j++) m |= cand[b0 + j];
        RS[r * stacks + s] = m;
      }
      for (let c = 0; c < n; c++) for (let t = 0; t < bands; t++) {
        let m = 0;
        for (let i = 0; i < br; i++) m |= cand[(t * br + i) * n + c];
        CS[c * bands + t] = m;
      }
      for (let t = 0; t < bands; t++) for (let s = 0; s < stacks; s++) {
        // box (t, s): a digit only in one of its rows leaves the rest of that row
        for (let i = 0; i < br; i++) {
          const r = t * br + i;
          let others = 0;
          for (let i2 = 0; i2 < br; i2++) if (i2 !== i) others |= RS[(t * br + i2) * stacks + s];
          const conf = RS[r * stacks + s] & ~others;
          if (conf) for (let s2 = 0; s2 < stacks; s2++) if (s2 !== s) for (let j = 0; j < bc; j++) changed = strike(r * n + s2 * bc + j, conf) || changed;
        }
        // … and only in one of its columns
        for (let j = 0; j < bc; j++) {
          const c = s * bc + j;
          let others = 0;
          for (let j2 = 0; j2 < bc; j2++) if (j2 !== j) others |= CS[(s * bc + j2) * bands + t];
          const conf = CS[c * bands + t] & ~others;
          if (conf) for (let t2 = 0; t2 < bands; t2++) if (t2 !== t) for (let i = 0; i < br; i++) changed = strike((t2 * br + i) * n + c, conf) || changed;
        }
      }
      // a row whose digit sits in one box only leaves the rest of that box
      for (let r = 0; r < n; r++) {
        const t = (r / br) | 0;
        for (let s = 0; s < stacks; s++) {
          let others = 0;
          for (let s2 = 0; s2 < stacks; s2++) if (s2 !== s) others |= RS[r * stacks + s2];
          const conf = RS[r * stacks + s] & ~others;
          if (conf) for (let i = 0; i < br; i++) {
            const r2 = t * br + i;
            if (r2 !== r) for (let j = 0; j < bc; j++) changed = strike(r2 * n + s * bc + j, conf) || changed;
          }
        }
      }
      // … and so does a column
      for (let c = 0; c < n; c++) {
        const s = (c / bc) | 0;
        for (let t = 0; t < bands; t++) {
          let others = 0;
          for (let t2 = 0; t2 < bands; t2++) if (t2 !== t) others |= CS[c * bands + t2];
          const conf = CS[c * bands + t] & ~others;
          if (conf) for (let j = 0; j < bc; j++) {
            const c2 = s * bc + j;
            if (c2 !== c) for (let i = 0; i < br; i++) changed = strike((t * br + i) * n + c2, conf) || changed;
          }
        }
      }
      return changed;
    }
    // two cells of a unit with the same two digits: the digits leave the rest
    function nakedPairs() {
      let changed = false;
      for (let u = 0; u < 3 * n; u++) {
        const base = u * n;
        for (let a = 0; a < n; a++) {
          const ca = U[base + a], m = cand[ca];
          if (!two(m)) continue;
          for (let b = a + 1; b < n; b++) {
            const cb = U[base + b];
            if (cand[cb] !== m) continue;
            for (let k = 0; k < n; k++) { const c = U[base + k]; if (c !== ca && c !== cb) changed = strike(c, m) || changed; }
          }
        }
      }
      return changed;
    }
    // two digits with the same two places in a unit: those cells keep only them
    const POS = new Int32Array(n);
    function hiddenPairs() {
      let changed = false;
      for (let u = 0; u < 3 * n; u++) {
        const base = u * n;
        POS.fill(0);
        for (let k = 0; k < n; k++) {
          let m = cand[U[base + k]];
          while (m) { const bit = m & -m; m ^= bit; POS[low(bit)] |= 1 << k; }
        }
        for (let d1 = 0; d1 < n; d1++) {
          const p = POS[d1];
          if (!two(p)) continue;
          for (let d2 = d1 + 1; d2 < n; d2++) {
            if (POS[d2] !== p) continue;
            const keep = (1 << d1) | (1 << d2);
            let q = p;
            while (q) { const kb = q & -q; q ^= kb; changed = strike(U[base + low(kb)], ~keep) || changed; }
          }
        }
      }
      return changed;
    }

    for (;;) {
      if (!empty || watched()) return { done: true, grid: g, cand, used };
      let k = hidden();
      if (k > 0) { used |= HIDDEN; continue; }
      if (k === 0 && (allow & NAKED)) {
        k = naked();
        if (k > 0) { used |= NAKED; continue; }
      }
      if (k < 0) return { done: false, broken: true, grid: g, cand, used };
      if ((allow & LOCKED) && locked()) { used |= LOCKED; continue; }
      if ((allow & NPAIR) && nakedPairs()) { used |= NPAIR; continue; }
      if ((allow & HPAIR) && hiddenPairs()) { used |= HPAIR; continue; }
      return { done: false, grid: g, cand, used };
    }
  }

  // ---------- search: count solutions up to `limit` within `budget` nodes ----------
  // R, when given, shuffles the branch order (used to fill a random grid).

  function search(G, vals, limit, budget, R) {
    const { n, N2, unitsOf, units, full } = G;
    const um = new Int32Array(3 * n), v = Int8Array.from(vals);
    for (let i = 0; i < N2; i++) if (v[i]) {
      const bit = 1 << (v[i] - 1), u = unitsOf[i];
      if ((um[u[0]] | um[u[1]] | um[u[2]]) & bit) return { count: 0, aborted: false, first: null };
      um[u[0]] |= bit; um[u[1]] |= bit; um[u[2]] |= bit;
    }
    let count = 0, nodes = 0, first = null;
    const cand = (i) => { const u = unitsOf[i]; return full & ~(um[u[0]] | um[u[1]] | um[u[2]]); };
    const place = (i, d, trail) => { const bit = 1 << (d - 1), u = unitsOf[i]; v[i] = d; um[u[0]] |= bit; um[u[1]] |= bit; um[u[2]] |= bit; trail.push(i); };
    const undo = (trail) => {
      for (let k = trail.length - 1; k >= 0; k--) {
        const i = trail[k], bit = ~(1 << (v[i] - 1)), u = unitsOf[i];
        um[u[0]] &= bit; um[u[1]] &= bit; um[u[2]] &= bit; v[i] = 0;
      }
    };
    function propagate(trail) {
      let changed = true;
      while (changed) {
        changed = false;
        for (let i = 0; i < N2; i++) if (!v[i]) {
          const c = cand(i);
          if (!c) return false;
          if (!(c & (c - 1))) { place(i, low(c) + 1, trail); changed = true; }
        }
        for (let u = 0; u < 3 * n; u++) {
          const cells = units[u];
          let once = 0, twice = 0;
          for (let k = 0; k < n; k++) { const i = cells[k]; if (!v[i]) { const c = cand(i); twice |= once & c; once |= c; } }
          const missing = full & ~um[u];
          if ((once & missing) !== missing) return false;
          let single = once & ~twice & missing;
          while (single) {
            const bit = single & -single; single &= single - 1;
            let at = -1;
            for (let k = 0; k < n; k++) { const i = cells[k]; if (!v[i] && (cand(i) & bit)) { at = i; break; } }
            if (at < 0) return false;
            place(at, low(bit) + 1, trail); changed = true;
          }
        }
      }
      return true;
    }
    function rec() {
      if (count >= limit || nodes > budget) return;
      nodes++;
      const trail = [];
      if (!propagate(trail)) { undo(trail); return; }
      let best = -1, bestCount = 99, bestMask = 0;
      for (let i = 0; i < N2; i++) if (!v[i]) {
        const c = cand(i), p = popcount(c);
        if (p < bestCount) { best = i; bestCount = p; bestMask = c; if (p === 2) break; }
      }
      if (best < 0) { count++; if (!first) first = Uint8Array.from(v); undo(trail); return; }
      const ds = [];
      for (let c = bestMask; c; c &= c - 1) ds.push(low(c) + 1);
      if (R) shuffle(ds, R);
      for (const d of ds) {
        const t = [];
        place(best, d, t); rec(); undo(t);
        if (count >= limit || nodes > budget) break;
      }
      undo(trail);
    }
    rec();
    return { count, aborted: nodes > budget, first };
  }

  // the same count, but every node runs the full solver before it branches:
  // far fewer nodes on big boards. budget counts solver runs.
  function deep(G, vals, limit, budget) {
    let count = 0, nodes = 0, aborted = false, first = null;
    function rec(grid) {
      if (nodes >= budget) { aborted = true; return; }
      nodes++;
      const res = logic(G, grid, BASIC, null);
      if (res.broken) return;
      if (res.done) { count++; if (!first) first = res.grid; return; }
      let best = -1, fewest = 99;
      for (let i = 0; i < G.N2; i++) if (!res.grid[i]) {
        const p = popcount(res.cand[i]);
        if (p < fewest) { best = i; fewest = p; if (p === 2) break; }
      }
      for (let m = res.cand[best]; m && count < limit && !aborted; m &= m - 1) {
        const next = Uint8Array.from(res.grid);
        next[best] = low(m) + 1;
        rec(next);
      }
    }
    rec(Uint8Array.from(vals));
    return { count, aborted: aborted && count < limit, first };
  }

  // ---------- grids and puzzles ----------

  // a random full grid: one random row, then a search with shuffled branches
  function fullGrid(G, R) {
    for (let attempt = 0; attempt < 40; attempt++) {
      const g = new Uint8Array(G.N2), row = shuffle(range(G.n), R);
      for (let c = 0; c < G.n; c++) g[c] = row[c] + 1;
      const res = search(G, g, 1, 20000, R);
      if (res.first) return res.first;
    }
    return patternGrid(G, R);
  }

  // fallback: the shifted pattern under random relabelling and line swaps
  function patternGrid(G, R) {
    const { n, br, bc, stacks, bands } = G, digits = shuffle(range(n), R), rows = [], cols = [];
    for (const t of shuffle(range(bands), R)) for (const i of shuffle(range(br), R)) rows.push(t * br + i);
    for (const s of shuffle(range(stacks), R)) for (const j of shuffle(range(bc), R)) cols.push(s * bc + j);
    const flip = br === bc && R() < 0.5, g = new Uint8Array(n * n);
    for (let r = 0; r < n; r++) for (let c = 0; c < n; c++) {
      const rr = rows[r], cc = cols[c], at = flip ? c * n + r : r * n + c;
      g[at] = digits[((rr % br) * bc + ((rr / br) | 0) + cc) % n] + 1;
    }
    return g;
  }

  // Is `solution` still the only one once `cells` are cleared from g? Another
  // solution would differ in a cleared cell, so every other digit there must
  // lead to a dead end; a search that runs out of budget counts as a no.
  function unique(G, g, solution, cells, budget) {
    const base = logic(G, g, BASIC, cells);
    if (base.done) return true;
    const work = base.grid;
    for (const c of cells) {
      if (work[c]) continue;
      for (let m = base.cand[c] & ~(1 << (solution[c] - 1)); m; m &= m - 1) {
        work[c] = low(m) + 1;
        const s = deep(G, work, 1, budget);
        work[c] = 0;
        if (s.count || s.aborted) return false;
      }
      work[c] = solution[c];
    }
    return true;
  }

  // Clear cells in symmetric pairs (i and its 180° twin), in random order, while
  // the level's techniques still solve the puzzle. `beyond`: a pair may also go
  // when the solution stays unique — on boards up to 16 × 16 in the same pass;
  // on bigger ones in a second pass, so the slow uniqueness checks stay few and
  // the puzzle never keeps more clues than the techniques alone would leave.
  function dig(G, solution, R, L, budget) {
    const N2 = G.N2, g = Uint8Array.from(solution), mixed = L.beyond && G.n <= 16, taken = [];
    const keep = Math.ceil(L.keep * N2), stopAt = L.margin ? 0 : keep;
    let clues = N2;
    const clear = (i, ok) => {
      const j = N2 - 1 - i, cells = i === j ? [i] : [i, j];
      g[i] = 0; g[j] = 0;
      if (ok(cells)) { clues -= cells.length; taken.push(cells); }
      else for (const c of cells) g[c] = solution[c];
    };
    const solves = (cells) => logic(G, g, L.allow, cells).done;
    const stays = (cells) => unique(G, g, solution, cells, budget);
    for (const i of shuffle(range(Math.ceil(N2 / 2)), R)) {
      if (clues <= stopAt) break;
      clear(i, mixed ? stays : solves);
    }
    if (L.beyond && !mixed) for (const i of shuffle(range(Math.ceil(N2 / 2)).filter((k) => g[k]), R)) clear(i, stays);
    if (L.margin) {
      // step back along the same path: every earlier state was solvable too
      const target = Math.max(keep, clues + Math.ceil(L.margin * N2));
      while (taken.length && clues + taken[taken.length - 1].length <= target) {
        const cells = taken.pop();
        for (const c of cells) g[c] = solution[c];
        clues += cells.length;
      }
    }
    return { puzzle: g, clues };
  }

  // a fallback pick: the harder technique wins, then fewer clues
  function harder(a, b) {
    const x = 31 - Math.clz32(a.used), y = 31 - Math.clz32(b.used);
    return x !== y ? x > y : a.clues < b.clues;
  }

  // the techniques a puzzle needs; ADVANCED when the basic set gets stuck
  function gradeGrid(G, puzzle) {
    const res = logic(G, puzzle, BASIC, null);
    return res.done ? res.used : res.used | ADVANCED;
  }

  function names(used) { return TECHNIQUES.filter((t) => used & t[0]).map((t) => t[1]); }

  function encode(g) { let s = ''; for (let i = 0; i < g.length; i++) s += g[i] ? g[i].toString(36) : '0'; return s; }

  function decode(size, text) {
    const N2 = size * size;
    if (!BOX[size]) throw new Error('size: one of ' + SIZES.join(', '));
    if (typeof text !== 'string' || text.length !== N2) throw new Error('expected ' + N2 + ' cells');
    const g = new Uint8Array(N2);
    for (let i = 0; i < N2; i++) {
      const ch = text[i];
      if (ch === '0' || ch === '.') continue;
      const v = parseInt(ch, 36);
      if (!(v >= 1 && v <= size)) throw new Error('bad cell ' + i + ': ' + ch);
      g[i] = v;
    }
    return g;
  }

  // ---------- public ----------

  // { size, level, seed? } → a new puzzle. The same seed always gives the same puzzle.
  function generate(opts) {
    const n = Number(opts && opts.size), level = Number(opts && opts.level);
    const G = geometry(n), L = LEVELS[level];
    if (!L) throw new Error('level: 1, 2, 3 or 4');
    const seed = opts.seed ? String(opts.seed).toLowerCase() : newSeed(), R = rng(seed);
    // budget: solver runs one uniqueness search may spend; tries: fresh grids for a
    // level's `need` (on 4 × 4 singles solve everything, on 6 × 6 the rest is rare)
    const budget = n <= 16 ? 200 : 50;
    const tries = !L.need ? 1 : n === 4 ? 20 : n === 6 ? 2000 : n <= 9 ? 200 : n <= 16 ? 20 : 4;
    let best = null;
    for (let t = 0; t < tries; t++) {
      const solution = fullGrid(G, R), d = dig(G, solution, R, L, budget);
      const used = gradeGrid(G, d.puzzle), fits = !L.need || (used & L.need) !== 0;
      const found = { solution, puzzle: d.puzzle, clues: d.clues, used };
      if (fits) { best = found; break; }
      if (!best || harder(found, best)) best = found;
    }
    return { size: n, box: BOX[n].slice(), level, givens: encode(best.puzzle), solution: encode(best.solution),
      clues: best.clues, techniques: names(best.used), seed };
  }

  // the same puzzle with its digits renamed gives the same key
  function canonical(size, givens) {
    const map = Object.create(null);
    let next = 0, out = size + ':';
    for (const ch of givens) {
      if (ch === '0' || ch === '.') { out += '0'; continue; }
      if (!map[ch]) map[ch] = (++next).toString(36);
      out += map[ch];
    }
    return out;
  }

  function clash(G, g) {
    const seen = new Int32Array(3 * G.n);
    for (let i = 0; i < G.N2; i++) if (g[i]) {
      const bit = 1 << (g[i] - 1), u = G.unitsOf[i];
      if ((seen[u[0]] | seen[u[1]] | seen[u[2]]) & bit) return true;
      seen[u[0]] |= bit; seen[u[1]] |= bit; seen[u[2]] |= bit;
    }
    return false;
  }

  // count solutions of any puzzle: { count: 0 | 1 | 2, aborted, solution }
  function solve(size, givens, budget) {
    const G = geometry(size), g = decode(size, givens);
    if (clash(G, g)) return { count: 0, aborted: false, solution: null };
    const res = logic(G, g, BASIC, null);
    if (res.broken) return { count: 0, aborted: false, solution: null };
    const s = res.done ? { count: 1, aborted: false, first: res.grid } : deep(G, res.grid, 2, budget || 2000);
    return { count: s.count, aborted: s.aborted, solution: s.count === 1 && !s.aborted ? encode(s.first) : null };
  }

  function grade(size, givens) { return names(gradeGrid(geometry(size), decode(size, givens))); }

  return { SIZES, BOX, LEVELS, TECHNIQUES: TECHNIQUES.map((t) => t[1]), generate, canonical, solve, grade, newSeed, encode, decode };
});
