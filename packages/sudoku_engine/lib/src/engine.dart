// Sudoku engine: puzzles for every board from 4 × 4 to 26 × 26.
//
// A line-by-line port of generator/sudoku.js. The same seed gives the same
// puzzle byte for byte as the JS version (see test/golden_test.dart), so the
// two can be swapped freely. Exactly one solution, clues symmetric under a
// 180° turn, and the level is set by the techniques a solver needs.
// Cells use the design system's format: one base-36 character per cell,
// 1–9 then a–q for 10–26, 0 = empty.
//
// Dart ints are 64-bit; every bit mask here holds at most 26 bits, so the
// only place that needs 32-bit masking is the random generator (sfc32).

import 'dart:math' as math;
import 'dart:typed_data';

/// Every board size that splits into equal rectangular boxes.
const List<int> sizes = [4, 6, 8, 9, 10, 12, 14, 15, 16, 18, 20, 21, 22, 24, 25, 26];

/// Rows × columns of one box for each size.
const Map<int, List<int>> boxes = {
  4: [2, 2], 6: [2, 3], 8: [2, 4], 9: [3, 3], 10: [2, 5], 12: [3, 4], 14: [2, 7], 15: [3, 5],
  16: [4, 4], 18: [3, 6], 20: [4, 5], 21: [3, 7], 22: [2, 11], 24: [4, 6], 25: [5, 5], 26: [2, 13],
};

// Techniques, simplest first. The solver always takes the simplest step
// available and starts over from the top after each one.
const int _hidden = 1, _naked = 2, _locked = 4, _npair = 8, _hpair = 16, _advanced = 32;
const int _singles = _hidden | _naked;
const int _basic = _singles | _locked | _npair | _hpair;
const List<(int, String)> _techniques = [
  (_hidden, 'hidden-single'), (_naked, 'naked-single'), (_locked, 'locked-candidates'),
  (_npair, 'naked-pair'), (_hpair, 'hidden-pair'), (_advanced, 'advanced'),
];

/// Technique names, simplest first.
final List<String> techniqueNames = [for (final t in _techniques) t.$2];

class _Level {
  final int allow;
  final double keep;
  final double margin;
  final bool beyond;
  final int need;
  const _Level({required this.allow, this.keep = 0, this.margin = 0, this.beyond = false, this.need = 0});
}

// allow — what the solver may use while clues are taken away;
// keep — the share of cells that stays filled at least;
// margin — and at least this share above the fewest clues the techniques allow;
// beyond — then take away more pairs while the solution stays unique;
// need — what the finished puzzle must require.
const Map<int, _Level> _levels = {
  1: _Level(allow: _hidden, keep: 0.52, margin: 0.10),
  2: _Level(allow: _singles, keep: 0.40),
  3: _Level(allow: _basic, need: _locked | _npair | _hpair),
  4: _Level(allow: _basic, beyond: true, need: _advanced),
};

// ---------- randomness: sfc32 with a 128-bit seed (32 hex digits) ----------

const int _m32 = 0xFFFFFFFF;
final RegExp _seedPattern = RegExp(r'^[0-9a-f]{32}$');

/// A fresh random seed: 32 hex digits.
String newSeed([math.Random? random]) {
  final r = random ?? math.Random.secure();
  final b = StringBuffer();
  for (var k = 0; k < 4; k++) {
    // two 16-bit halves: Random.nextInt takes at most 2^32
    final w = (r.nextInt(1 << 16) << 16) | r.nextInt(1 << 16);
    b.write(w.toRadixString(16).padLeft(8, '0'));
  }
  return b.toString();
}

typedef _Rng = double Function();

_Rng _rng(String seed) {
  if (!_seedPattern.hasMatch(seed)) throw ArgumentError('seed: 32 hex digits');
  var a = int.parse(seed.substring(0, 8), radix: 16);
  var b = int.parse(seed.substring(8, 16), radix: 16);
  var c = int.parse(seed.substring(16, 24), radix: 16);
  var d = int.parse(seed.substring(24, 32), radix: 16);
  double next() {
    final t = (a + b + d) & _m32;
    d = (d + 1) & _m32;
    a = b ^ (b >> 9);
    b = (c + (c << 3)) & _m32;
    c = ((c << 21) | (c >> 11)) & _m32;
    c = (c + t) & _m32;
    return t / 4294967296;
  }

  for (var k = 0; k < 16; k++) {
    next();
  }
  return next;
}

List<int> _shuffle(List<int> a, _Rng r) {
  for (var i = a.length - 1; i > 0; i--) {
    final j = (r() * (i + 1)).floor();
    final t = a[i];
    a[i] = a[j];
    a[j] = t;
  }
  return a;
}

List<int> _range(int k) => List<int>.generate(k, (i) => i);

int _popcount(int x) {
  var n = 0;
  while (x != 0) {
    x &= x - 1;
    n++;
  }
  return n;
}

/// Index of the lowest set bit.
int _low(int x) => (x & -x).bitLength - 1;

/// Exactly two bits set.
bool _two(int x) {
  final y = x & (x - 1);
  return y != 0 && (y & (y - 1)) == 0;
}

// ---------- board geometry ----------

class _Geo {
  final int n, n2, br, bc, stacks, bands, full;
  final List<List<int>> units;
  final List<List<int>> unitsOf;
  final Int32List unitCells;
  final Int32List peerStart;
  final Int32List peers;
  _Geo(this.n, this.n2, this.br, this.bc, this.stacks, this.bands, this.full, this.units, this.unitsOf,
      this.unitCells, this.peerStart, this.peers);
}

final Map<int, _Geo> _geoCache = {};

_Geo _geometry(int n) {
  final cached = _geoCache[n];
  if (cached != null) return cached;
  final box = boxes[n];
  if (box == null) throw ArgumentError('size: one of ${sizes.join(', ')}');
  final br = box[0], bc = box[1], n2 = n * n, stacks = n ~/ bc, bands = n ~/ br;
  final units = List<List<int>>.generate(3 * n, (_) => <int>[]);
  final unitsOf = <List<int>>[];
  final unitCells = Int32List(3 * n2);
  final fill = Int32List(3 * n);
  for (var i = 0; i < n2; i++) {
    final r = i ~/ n, c = i % n, b = (r ~/ br) * stacks + (c ~/ bc);
    final us = [r, n + c, 2 * n + b];
    unitsOf.add(us);
    for (final u in us) {
      units[u].add(i);
      unitCells[u * n + fill[u]++] = i;
    }
  }
  final peerStart = Int32List(n2 + 1);
  final list = <int>[];
  for (var i = 0; i < n2; i++) {
    final seen = <int>{};
    for (final u in unitsOf[i]) {
      for (final j in units[u]) {
        if (j != i) seen.add(j);
      }
    }
    peerStart[i] = list.length;
    list.addAll(seen);
  }
  peerStart[n2] = list.length;
  return _geoCache[n] = _Geo(n, n2, br, bc, stacks, bands, (1 << n) - 1, units, unitsOf, unitCells, peerStart,
      Int32List.fromList(list));
}

// ---------- logic solver ----------
// Runs the allowed techniques, simplest first. done: the grid is full, or
// every cell in `watch` is filled. Every step is a sound deduction, so a
// finished run proves the solution is unique; `grid` keeps what was placed.

class _Logic {
  final bool done;
  final bool broken;
  final Uint8List grid;
  final Int32List cand;
  final int used;
  _Logic(this.done, this.broken, this.grid, this.cand, this.used);
}

_Logic _logic(_Geo geo, List<int> vals, int allow, List<int>? watch) {
  final n = geo.n, n2 = geo.n2, br = geo.br, bc = geo.bc, stacks = geo.stacks, bands = geo.bands;
  final full = geo.full;
  final u = geo.unitCells, ps = geo.peerStart, p = geo.peers;
  final g = Uint8List(n2);
  final cand = Int32List(n2);
  var empty = 0, used = 0;
  for (var i = 0; i < n2; i++) {
    g[i] = vals[i];
    if (vals[i] == 0) {
      cand[i] = full;
      empty++;
    }
  }
  for (var i = 0; i < n2; i++) {
    if (g[i] != 0) {
      final m = ~(1 << (g[i] - 1));
      for (var k = ps[i]; k < ps[i + 1]; k++) {
        cand[p[k]] &= m;
      }
    }
  }
  void place(int i, int d) {
    g[i] = d;
    cand[i] = 0;
    empty--;
    final m = ~(1 << (d - 1));
    for (var k = ps[i]; k < ps[i + 1]; k++) {
      cand[p[k]] &= m;
    }
  }

  bool watched() {
    if (watch == null) return false;
    for (var k = 0; k < watch.length; k++) {
      if (g[watch[k]] == 0) return false;
    }
    return true;
  }

  // a digit with one place left in a row, column or box
  int hidden() {
    var placed = 0;
    for (var un = 0; un < 3 * n; un++) {
      final base = un * n;
      var once = 0, twice = 0, have = 0;
      for (var k = 0; k < n; k++) {
        final c = u[base + k], m = cand[c];
        twice |= once & m;
        once |= m;
        if (g[c] != 0) have |= 1 << (g[c] - 1);
      }
      if ((once | have) != full) return -1;
      var single = once & ~twice;
      while (single != 0) {
        final bit = single & -single;
        single ^= bit;
        for (var k = 0; k < n; k++) {
          final c = u[base + k];
          if (cand[c] & bit != 0) {
            place(c, _low(bit) + 1);
            placed++;
            break;
          }
        }
      }
    }
    return placed;
  }

  // a cell with one digit left
  int naked() {
    var placed = 0;
    for (var i = 0; i < n2; i++) {
      if (g[i] == 0) {
        final c = cand[i];
        if (c == 0) return -1;
        if (c & (c - 1) == 0) {
          place(i, _low(c) + 1);
          placed++;
        }
      }
    }
    return placed;
  }

  bool strike(int i, int mask) {
    if (cand[i] & mask != 0) {
      cand[i] &= ~mask;
      return true;
    }
    return false;
  }

  // pointing and claiming: a digit locked into the crossing of a box and a line
  final rs = Int32List(n * stacks), cs = Int32List(n * bands);
  bool locked() {
    var changed = false;
    for (var r = 0; r < n; r++) {
      for (var s = 0; s < stacks; s++) {
        var m = 0;
        final b0 = r * n + s * bc;
        for (var j = 0; j < bc; j++) {
          m |= cand[b0 + j];
        }
        rs[r * stacks + s] = m;
      }
    }
    for (var c = 0; c < n; c++) {
      for (var t = 0; t < bands; t++) {
        var m = 0;
        for (var i = 0; i < br; i++) {
          m |= cand[(t * br + i) * n + c];
        }
        cs[c * bands + t] = m;
      }
    }
    for (var t = 0; t < bands; t++) {
      for (var s = 0; s < stacks; s++) {
        // box (t, s): a digit only in one of its rows leaves the rest of that row
        for (var i = 0; i < br; i++) {
          final r = t * br + i;
          var others = 0;
          for (var i2 = 0; i2 < br; i2++) {
            if (i2 != i) others |= rs[(t * br + i2) * stacks + s];
          }
          final conf = rs[r * stacks + s] & ~others;
          if (conf != 0) {
            for (var s2 = 0; s2 < stacks; s2++) {
              if (s2 != s) {
                for (var j = 0; j < bc; j++) {
                  changed = strike(r * n + s2 * bc + j, conf) || changed;
                }
              }
            }
          }
        }
        // … and only in one of its columns
        for (var j = 0; j < bc; j++) {
          final c = s * bc + j;
          var others = 0;
          for (var j2 = 0; j2 < bc; j2++) {
            if (j2 != j) others |= cs[(s * bc + j2) * bands + t];
          }
          final conf = cs[c * bands + t] & ~others;
          if (conf != 0) {
            for (var t2 = 0; t2 < bands; t2++) {
              if (t2 != t) {
                for (var i = 0; i < br; i++) {
                  changed = strike((t2 * br + i) * n + c, conf) || changed;
                }
              }
            }
          }
        }
      }
    }
    // a row whose digit sits in one box only leaves the rest of that box
    for (var r = 0; r < n; r++) {
      final t = r ~/ br;
      for (var s = 0; s < stacks; s++) {
        var others = 0;
        for (var s2 = 0; s2 < stacks; s2++) {
          if (s2 != s) others |= rs[r * stacks + s2];
        }
        final conf = rs[r * stacks + s] & ~others;
        if (conf != 0) {
          for (var i = 0; i < br; i++) {
            final r2 = t * br + i;
            if (r2 != r) {
              for (var j = 0; j < bc; j++) {
                changed = strike(r2 * n + s * bc + j, conf) || changed;
              }
            }
          }
        }
      }
    }
    // … and so does a column
    for (var c = 0; c < n; c++) {
      final s = c ~/ bc;
      for (var t = 0; t < bands; t++) {
        var others = 0;
        for (var t2 = 0; t2 < bands; t2++) {
          if (t2 != t) others |= cs[c * bands + t2];
        }
        final conf = cs[c * bands + t] & ~others;
        if (conf != 0) {
          for (var j = 0; j < bc; j++) {
            final c2 = s * bc + j;
            if (c2 != c) {
              for (var i = 0; i < br; i++) {
                changed = strike((t * br + i) * n + c2, conf) || changed;
              }
            }
          }
        }
      }
    }
    return changed;
  }

  // two cells of a unit with the same two digits: the digits leave the rest
  bool nakedPairs() {
    var changed = false;
    for (var un = 0; un < 3 * n; un++) {
      final base = un * n;
      for (var a = 0; a < n; a++) {
        final ca = u[base + a], m = cand[ca];
        if (!_two(m)) continue;
        for (var b = a + 1; b < n; b++) {
          final cb = u[base + b];
          if (cand[cb] != m) continue;
          for (var k = 0; k < n; k++) {
            final c = u[base + k];
            if (c != ca && c != cb) changed = strike(c, m) || changed;
          }
        }
      }
    }
    return changed;
  }

  // two digits with the same two places in a unit: those cells keep only them
  final pos = Int32List(n);
  bool hiddenPairs() {
    var changed = false;
    for (var un = 0; un < 3 * n; un++) {
      final base = un * n;
      pos.fillRange(0, n, 0);
      for (var k = 0; k < n; k++) {
        var m = cand[u[base + k]];
        while (m != 0) {
          final bit = m & -m;
          m ^= bit;
          pos[_low(bit)] |= 1 << k;
        }
      }
      for (var d1 = 0; d1 < n; d1++) {
        final pp = pos[d1];
        if (!_two(pp)) continue;
        for (var d2 = d1 + 1; d2 < n; d2++) {
          if (pos[d2] != pp) continue;
          final keep = (1 << d1) | (1 << d2);
          var q = pp;
          while (q != 0) {
            final kb = q & -q;
            q ^= kb;
            changed = strike(u[base + _low(kb)], ~keep) || changed;
          }
        }
      }
    }
    return changed;
  }

  for (;;) {
    if (empty == 0 || watched()) return _Logic(true, false, g, cand, used);
    var k = hidden();
    if (k > 0) {
      used |= _hidden;
      continue;
    }
    if (k == 0 && (allow & _naked) != 0) {
      k = naked();
      if (k > 0) {
        used |= _naked;
        continue;
      }
    }
    if (k < 0) return _Logic(false, true, g, cand, used);
    if ((allow & _locked) != 0 && locked()) {
      used |= _locked;
      continue;
    }
    if ((allow & _npair) != 0 && nakedPairs()) {
      used |= _npair;
      continue;
    }
    if ((allow & _hpair) != 0 && hiddenPairs()) {
      used |= _hpair;
      continue;
    }
    return _Logic(false, false, g, cand, used);
  }
}

// ---------- search: count solutions up to `limit` within `budget` nodes ----------
// r, when given, shuffles the branch order (used to fill a random grid).

class _Count {
  final int count;
  final bool aborted;
  final Uint8List? first;
  _Count(this.count, this.aborted, this.first);
}

_Count _search(_Geo geo, List<int> vals, int limit, int budget, _Rng? r) {
  final n = geo.n, n2 = geo.n2, unitsOf = geo.unitsOf, units = geo.units, full = geo.full;
  final um = Int32List(3 * n);
  final v = Int8List.fromList(vals);
  for (var i = 0; i < n2; i++) {
    if (v[i] != 0) {
      final bit = 1 << (v[i] - 1), us = unitsOf[i];
      if ((um[us[0]] | um[us[1]] | um[us[2]]) & bit != 0) return _Count(0, false, null);
      um[us[0]] |= bit;
      um[us[1]] |= bit;
      um[us[2]] |= bit;
    }
  }
  var count = 0, nodes = 0;
  Uint8List? first;
  int cand(int i) {
    final us = unitsOf[i];
    return full & ~(um[us[0]] | um[us[1]] | um[us[2]]);
  }

  void place(int i, int d, List<int> trail) {
    final bit = 1 << (d - 1), us = unitsOf[i];
    v[i] = d;
    um[us[0]] |= bit;
    um[us[1]] |= bit;
    um[us[2]] |= bit;
    trail.add(i);
  }

  void undo(List<int> trail) {
    for (var k = trail.length - 1; k >= 0; k--) {
      final i = trail[k], bit = ~(1 << (v[i] - 1)), us = unitsOf[i];
      um[us[0]] &= bit;
      um[us[1]] &= bit;
      um[us[2]] &= bit;
      v[i] = 0;
    }
  }

  bool propagate(List<int> trail) {
    var changed = true;
    while (changed) {
      changed = false;
      for (var i = 0; i < n2; i++) {
        if (v[i] == 0) {
          final c = cand(i);
          if (c == 0) return false;
          if (c & (c - 1) == 0) {
            place(i, _low(c) + 1, trail);
            changed = true;
          }
        }
      }
      for (var un = 0; un < 3 * n; un++) {
        final cells = units[un];
        var once = 0, twice = 0;
        for (var k = 0; k < n; k++) {
          final i = cells[k];
          if (v[i] == 0) {
            final c = cand(i);
            twice |= once & c;
            once |= c;
          }
        }
        final missing = full & ~um[un];
        if ((once & missing) != missing) return false;
        var single = once & ~twice & missing;
        while (single != 0) {
          final bit = single & -single;
          single &= single - 1;
          var at = -1;
          for (var k = 0; k < n; k++) {
            final i = cells[k];
            if (v[i] == 0 && (cand(i) & bit) != 0) {
              at = i;
              break;
            }
          }
          if (at < 0) return false;
          place(at, _low(bit) + 1, trail);
          changed = true;
        }
      }
    }
    return true;
  }

  void rec() {
    if (count >= limit || nodes > budget) return;
    nodes++;
    final trail = <int>[];
    if (!propagate(trail)) {
      undo(trail);
      return;
    }
    var best = -1, bestCount = 99, bestMask = 0;
    for (var i = 0; i < n2; i++) {
      if (v[i] == 0) {
        final c = cand(i), pc = _popcount(c);
        if (pc < bestCount) {
          best = i;
          bestCount = pc;
          bestMask = c;
          if (pc == 2) break;
        }
      }
    }
    if (best < 0) {
      count++;
      first ??= Uint8List.fromList(v);
      undo(trail);
      return;
    }
    final ds = <int>[];
    for (var c = bestMask; c != 0; c &= c - 1) {
      ds.add(_low(c) + 1);
    }
    if (r != null) _shuffle(ds, r);
    for (final d in ds) {
      final t = <int>[];
      place(best, d, t);
      rec();
      undo(t);
      if (count >= limit || nodes > budget) break;
    }
    undo(trail);
  }

  rec();
  return _Count(count, nodes > budget, first);
}

// the same count, but every node runs the full solver before it branches:
// far fewer nodes on big boards. budget counts solver runs.
_Count _deep(_Geo geo, List<int> vals, int limit, int budget) {
  var count = 0, nodes = 0, aborted = false;
  Uint8List? first;
  void rec(Uint8List grid) {
    if (nodes >= budget) {
      aborted = true;
      return;
    }
    nodes++;
    final res = _logic(geo, grid, _basic, null);
    if (res.broken) return;
    if (res.done) {
      count++;
      first ??= res.grid;
      return;
    }
    var best = -1, fewest = 99;
    for (var i = 0; i < geo.n2; i++) {
      if (res.grid[i] == 0) {
        final pc = _popcount(res.cand[i]);
        if (pc < fewest) {
          best = i;
          fewest = pc;
          if (pc == 2) break;
        }
      }
    }
    for (var m = res.cand[best]; m != 0 && count < limit && !aborted; m &= m - 1) {
      final next = Uint8List.fromList(res.grid);
      next[best] = _low(m) + 1;
      rec(next);
    }
  }

  rec(Uint8List.fromList(vals));
  return _Count(count, aborted && count < limit, first);
}

// ---------- grids and puzzles ----------

// a random full grid: one random row, then a search with shuffled branches
Uint8List _fullGrid(_Geo geo, _Rng r) {
  for (var attempt = 0; attempt < 40; attempt++) {
    final g = Uint8List(geo.n2);
    final row = _shuffle(_range(geo.n), r);
    for (var c = 0; c < geo.n; c++) {
      g[c] = row[c] + 1;
    }
    final res = _search(geo, g, 1, 20000, r);
    if (res.first != null) return res.first!;
  }
  return _patternGrid(geo, r);
}

// fallback: the shifted pattern under random relabelling and line swaps
Uint8List _patternGrid(_Geo geo, _Rng r) {
  final n = geo.n, br = geo.br, bc = geo.bc;
  final digits = _shuffle(_range(n), r);
  final rows = <int>[], cols = <int>[];
  for (final t in _shuffle(_range(geo.bands), r)) {
    for (final i in _shuffle(_range(br), r)) {
      rows.add(t * br + i);
    }
  }
  for (final s in _shuffle(_range(geo.stacks), r)) {
    for (final j in _shuffle(_range(bc), r)) {
      cols.add(s * bc + j);
    }
  }
  final flip = br == bc && r() < 0.5;
  final g = Uint8List(n * n);
  for (var row = 0; row < n; row++) {
    for (var col = 0; col < n; col++) {
      final rr = rows[row], cc = cols[col], at = flip ? col * n + row : row * n + col;
      g[at] = digits[((rr % br) * bc + (rr ~/ br) + cc) % n] + 1;
    }
  }
  return g;
}

// Is `solution` still the only one once `cells` are cleared from g?
bool _unique(_Geo geo, Uint8List g, Uint8List solution, List<int> cells, int budget) {
  final base = _logic(geo, g, _basic, cells);
  if (base.done) return true;
  final work = base.grid;
  for (final c in cells) {
    if (work[c] != 0) continue;
    for (var m = base.cand[c] & ~(1 << (solution[c] - 1)); m != 0; m &= m - 1) {
      work[c] = _low(m) + 1;
      final s = _deep(geo, work, 1, budget);
      work[c] = 0;
      if (s.count > 0 || s.aborted) return false;
    }
    work[c] = solution[c];
  }
  return true;
}

class _Dug {
  final Uint8List puzzle;
  final int clues;
  _Dug(this.puzzle, this.clues);
}

// Clear cells in symmetric pairs (i and its 180° twin), in random order, while
// the level's techniques still solve the puzzle.
_Dug _dig(_Geo geo, Uint8List solution, _Rng r, _Level level, int budget) {
  final n2 = geo.n2;
  final g = Uint8List.fromList(solution);
  final mixed = level.beyond && geo.n <= 16;
  final taken = <List<int>>[];
  final keep = (level.keep * n2).ceil();
  final stopAt = level.margin != 0 ? 0 : keep;
  var clues = n2;
  void clear(int i, bool Function(List<int>) ok) {
    final j = n2 - 1 - i;
    final cells = i == j ? [i] : [i, j];
    g[i] = 0;
    g[j] = 0;
    if (ok(cells)) {
      clues -= cells.length;
      taken.add(cells);
    } else {
      for (final c in cells) {
        g[c] = solution[c];
      }
    }
  }

  bool solves(List<int> cells) => _logic(geo, g, level.allow, cells).done;
  bool stays(List<int> cells) => _unique(geo, g, solution, cells, budget);
  for (final i in _shuffle(_range((n2 / 2).ceil()), r)) {
    if (clues <= stopAt) break;
    clear(i, mixed ? stays : solves);
  }
  if (level.beyond && !mixed) {
    final rest = _range((n2 / 2).ceil()).where((k) => g[k] != 0).toList();
    for (final i in _shuffle(rest, r)) {
      clear(i, stays);
    }
  }
  if (level.margin != 0) {
    // step back along the same path: every earlier state was solvable too
    final target = math.max(keep, clues + (level.margin * n2).ceil());
    while (taken.isNotEmpty && clues + taken.last.length <= target) {
      final cells = taken.removeLast();
      for (final c in cells) {
        g[c] = solution[c];
      }
      clues += cells.length;
    }
  }
  return _Dug(g, clues);
}

class _Found {
  final Uint8List solution, puzzle;
  final int clues, used;
  _Found(this.solution, this.puzzle, this.clues, this.used);
}

int _top(int used) => used == 0 ? -1 : used.bitLength - 1; // 31 - clz32

// a fallback pick: the harder technique wins, then fewer clues
bool _harder(_Found a, _Found b) {
  final x = _top(a.used), y = _top(b.used);
  return x != y ? x > y : a.clues < b.clues;
}

// the techniques a puzzle needs; ADVANCED when the basic set gets stuck
int _gradeGrid(_Geo geo, List<int> puzzle) {
  final res = _logic(geo, puzzle, _basic, null);
  return res.done ? res.used : res.used | _advanced;
}

List<String> _names(int used) => [for (final t in _techniques) if (used & t.$1 != 0) t.$2];

/// Board values to the base-36 text format.
String encode(List<int> g) {
  final b = StringBuffer();
  for (final v in g) {
    b.write(v != 0 ? v.toRadixString(36) : '0');
  }
  return b.toString();
}

/// The base-36 text format to board values (0 = empty). '.' also means empty.
Uint8List decode(int size, String text) {
  final n2 = size * size;
  if (!boxes.containsKey(size)) throw ArgumentError('size: one of ${sizes.join(', ')}');
  if (text.length != n2) throw ArgumentError('expected $n2 cells');
  final g = Uint8List(n2);
  for (var i = 0; i < n2; i++) {
    final ch = text[i];
    if (ch == '0' || ch == '.') continue;
    final v = int.tryParse(ch, radix: 36);
    if (v == null || v < 1 || v > size) throw ArgumentError('bad cell $i: $ch');
    g[i] = v;
  }
  return g;
}

/// A generated puzzle.
class Puzzle {
  final int size;
  final List<int> box;
  final int level;
  final String givens;
  final String solution;
  final int clues;
  final List<String> techniques;
  final String seed;
  const Puzzle({
    required this.size,
    required this.box,
    required this.level,
    required this.givens,
    required this.solution,
    required this.clues,
    required this.techniques,
    required this.seed,
  });

  Map<String, Object?> toJson() => {
        'size': size,
        'box': box,
        'level': level,
        'givens': givens,
        'solution': solution,
        'clues': clues,
        'techniques': techniques,
        'seed': seed,
      };

  factory Puzzle.fromJson(Map<String, Object?> j) => Puzzle(
        size: j['size'] as int,
        box: (j['box'] as List).cast<int>(),
        level: j['level'] as int,
        givens: j['givens'] as String,
        solution: j['solution'] as String,
        clues: j['clues'] as int,
        techniques: (j['techniques'] as List).cast<String>(),
        seed: j['seed'] as String,
      );
}

/// A new puzzle for [size] and [level] (1–4). The same seed always gives the same puzzle.
Puzzle generate({required int size, required int level, String? seed}) {
  final geo = _geometry(size);
  final lv = _levels[level];
  if (lv == null) throw ArgumentError('level: 1, 2, 3 or 4');
  final s = seed != null ? seed.toLowerCase() : newSeed();
  final r = _rng(s);
  // budget: solver runs one uniqueness search may spend; tries: fresh grids for a level's `need`
  final budget = size <= 16 ? 200 : 50;
  final tries = lv.need == 0
      ? 1
      : size == 4
          ? 20
          : size == 6
              ? 2000
              : size <= 9
                  ? 200
                  : size <= 16
                      ? 20
                      : 4;
  _Found? best;
  for (var t = 0; t < tries; t++) {
    final solution = _fullGrid(geo, r);
    final d = _dig(geo, solution, r, lv, budget);
    final used = _gradeGrid(geo, d.puzzle);
    final fits = lv.need == 0 || (used & lv.need) != 0;
    final found = _Found(solution, d.puzzle, d.clues, used);
    if (fits) {
      best = found;
      break;
    }
    if (best == null || _harder(found, best)) best = found;
  }
  return Puzzle(
    size: size,
    box: List<int>.of(boxes[size]!),
    level: level,
    givens: encode(best!.puzzle),
    solution: encode(best.solution),
    clues: best.clues,
    techniques: _names(best.used),
    seed: s,
  );
}

/// The same puzzle with its digits renamed gives the same key. SHA-256 of it is the fingerprint.
String canonical(int size, String givens) {
  final map = <String, String>{};
  var next = 0;
  final out = StringBuffer('$size:');
  for (var k = 0; k < givens.length; k++) {
    final ch = givens[k];
    if (ch == '0' || ch == '.') {
      out.write('0');
      continue;
    }
    out.write(map.putIfAbsent(ch, () => (++next).toRadixString(36)));
  }
  return out.toString();
}

bool _clash(_Geo geo, List<int> g) {
  final seen = Int32List(3 * geo.n);
  for (var i = 0; i < geo.n2; i++) {
    if (g[i] != 0) {
      final bit = 1 << (g[i] - 1), us = geo.unitsOf[i];
      if ((seen[us[0]] | seen[us[1]] | seen[us[2]]) & bit != 0) return true;
      seen[us[0]] |= bit;
      seen[us[1]] |= bit;
      seen[us[2]] |= bit;
    }
  }
  return false;
}

/// The result of [solve]: count is 0, 1 or 2 (two or more).
class Solution {
  final int count;
  final bool aborted;
  final String? solution;
  const Solution(this.count, this.aborted, this.solution);
}

/// Counts the solutions of any puzzle, up to two.
Solution solve(int size, String givens, [int budget = 2000]) {
  final geo = _geometry(size);
  final g = decode(size, givens);
  if (_clash(geo, g)) return const Solution(0, false, null);
  final res = _logic(geo, g, _basic, null);
  if (res.broken) return const Solution(0, false, null);
  final s = res.done ? _Count(1, false, res.grid) : _deep(geo, res.grid, 2, budget);
  return Solution(s.count, s.aborted, s.count == 1 && !s.aborted ? encode(s.first!) : null);
}

/// The techniques a puzzle needs, simplest first.
List<String> grade(int size, String givens) => _names(_gradeGrid(_geometry(size), decode(size, givens)));
