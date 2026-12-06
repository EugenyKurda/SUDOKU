// The state of one game and every move on it, as pure functions without UI.
// Rules from the design system: input is never checked, a digit stands as it is
// put; the game is solved when the board matches the solution; a countdown game
// ends at zero. Hints: three per game, or none at all.
import 'package:sudoku_engine/sudoku_engine.dart' show boxes;

enum TimerMode { up, down, off }

enum GameStatus { play, solved, over }

/// What the new game screen chooses: the rules a game keeps to its end.
class Rules {
  final int size;
  final int level;
  final TimerMode timer;

  /// Minutes, for [TimerMode.down]: 10, 20, 30 or 60.
  final int limit;
  final bool hints;

  const Rules({this.size = 9, this.level = 2, this.timer = TimerMode.up, this.limit = 20, this.hints = true});

  static const limits = [10, 20, 30, 60];
  static const hintsPerGame = 3;

  Rules copyWith({int? size, int? level, TimerMode? timer, int? limit, bool? hints}) => Rules(
    size: size ?? this.size,
    level: level ?? this.level,
    timer: timer ?? this.timer,
    limit: limit ?? this.limit,
    hints: hints ?? this.hints,
  );

  Map<String, Object?> toJson() => {
    'size': size,
    'level': level,
    'timer': timer.name,
    'limit': limit,
    'hints': hints ? 'on' : 'off',
  };

  factory Rules.fromJson(Map<String, Object?> j) => Rules(
    size: boxes.containsKey(j['size']) ? j['size'] as int : 9,
    level: (j['level'] as int?)?.clamp(1, 4) ?? 2,
    timer: TimerMode.values.asNameMap()[j['timer']] ?? TimerMode.up,
    limit: limits.contains(j['limit']) ? j['limit'] as int : 20,
    hints: j['hints'] != 'off',
  );

  @override
  bool operator ==(Object other) =>
      other is Rules &&
      other.size == size &&
      other.level == level &&
      other.timer == timer &&
      other.limit == limit &&
      other.hints == hints;

  @override
  int get hashCode => Object.hash(size, level, timer, limit, hints);
}

/// Entries and notes before a move, for undo.
class Snapshot {
  final List<int> entries;
  final Map<int, List<int>> notes;
  const Snapshot(this.entries, this.notes);
}

List<int> parseCells(String s) => [for (var i = 0; i < s.length; i++) int.tryParse(s[i], radix: 36) ?? 0];
String cellsToString(List<int> v) => v.map((x) => x == 0 ? '0' : x.toRadixString(36)).join();

/// The cell nearest the centre: (4, 4) on 9 × 9, (12, 12) on 26 × 26.
int centreCell(int n) {
  final m = (n - 1) ~/ 2;
  return m * n + m;
}

/// Cells that share a row, a column or a box with [i].
List<int> peersOf(int n, int i) {
  final b = boxes[n]!, br = b[0], bc = b[1], r = i ~/ n, c = i % n;
  return [
    for (var j = 0; j < n * n; j++)
      if (j != i && (j ~/ n == r || j % n == c || ((j ~/ n) ~/ br == r ~/ br && (j % n) ~/ bc == c ~/ bc))) j,
  ];
}

class Game {
  final String id;
  final Rules rules;
  final List<int> givens;
  final List<int> solution;
  final String fingerprint;
  final List<int> entries;
  final Map<int, List<int>> notes;
  final int? selected;
  final bool notesMode;
  final bool paused;
  final bool loupe;

  /// Hints left, or null in a game without hints.
  final int? hints;
  final List<Snapshot> history;

  /// Seconds played. On a countdown the time left is limit × 60 − elapsed.
  final int elapsed;
  final GameStatus status;
  final DateTime createdAt;

  /// The daily puzzle's date ("2026-12-06"), or null for a new game.
  final String? day;

  const Game({
    required this.id,
    required this.rules,
    required this.givens,
    required this.solution,
    required this.fingerprint,
    required this.entries,
    required this.notes,
    required this.selected,
    required this.notesMode,
    required this.paused,
    required this.loupe,
    required this.hints,
    required this.history,
    required this.elapsed,
    required this.status,
    required this.createdAt,
    this.day,
  });

  factory Game.start({
    required String id,
    required Rules rules,
    required String givens,
    required String solution,
    required String fingerprint,
    String? day,
    DateTime? now,
  }) {
    final n = rules.size;
    return Game(
      id: id,
      rules: rules,
      givens: parseCells(givens),
      solution: parseCells(solution),
      fingerprint: fingerprint,
      entries: List.filled(n * n, 0),
      notes: const {},
      selected: centreCell(n),
      notesMode: false,
      paused: false,
      loupe: false,
      hints: rules.hints ? Rules.hintsPerGame : null,
      history: const [],
      elapsed: 0,
      status: GameStatus.play,
      createdAt: now ?? DateTime.now().toUtc(),
      day: day,
    );
  }

  int get size => rules.size;
  bool get canUndo => history.isNotEmpty;
  int? get hintsUsed => hints == null ? null : Rules.hintsPerGame - hints!;
  bool get isPlaying => status == GameStatus.play;
  bool get isDaily => day != null;

  /// The clock as shown: elapsed on a stopwatch, the time left on a countdown.
  int get clock => rules.timer == TimerMode.down ? (rules.limit * 60 - elapsed).clamp(0, 1 << 30) : elapsed;

  /// The value standing in a cell: the given or the player's entry.
  int valueAt(int i) => givens[i] != 0 ? givens[i] : entries[i];

  /// Cells filled, givens included.
  int get filled => [for (var i = 0; i < givens.length; i++) valueAt(i)].where((v) => v != 0).length;

  /// Symbols placed n times: their keys fade out.
  Set<int> get doneSymbols {
    final n = size, count = List.filled(n + 1, 0);
    for (var i = 0; i < n * n; i++) {
      final v = valueAt(i);
      if (v != 0) count[v]++;
    }
    return {
      for (var d = 1; d <= n; d++)
        if (count[d] >= n) d,
    };
  }

  Game copyWith({
    List<int>? entries,
    Map<int, List<int>>? notes,
    int? Function()? selected,
    bool? notesMode,
    bool? paused,
    bool? loupe,
    int? Function()? hints,
    List<Snapshot>? history,
    int? elapsed,
    GameStatus? status,
  }) => Game(
    id: id,
    rules: rules,
    givens: givens,
    solution: solution,
    fingerprint: fingerprint,
    entries: entries ?? this.entries,
    notes: notes ?? this.notes,
    selected: selected != null ? selected() : this.selected,
    notesMode: notesMode ?? this.notesMode,
    paused: paused ?? this.paused,
    loupe: loupe ?? this.loupe,
    hints: hints != null ? hints() : this.hints,
    history: history ?? this.history,
    elapsed: elapsed ?? this.elapsed,
    status: status ?? this.status,
    createdAt: createdAt,
    day: day,
  );

  Snapshot get _snap => Snapshot(entries, notes);

  /// Undo depth kept; older moves drop off.
  static const maxHistory = 500;

  List<Snapshot> get _pushed {
    final h = [...history, _snap];
    return h.length > maxHistory ? h.sublist(h.length - maxHistory) : h;
  }

  // ---------------- moves ----------------

  Game select(int i) => paused ? this : copyWith(selected: () => i);

  /// Places d in cell i: its notes leave the row, column and box. Nothing is checked.
  Game _place(int i, int d, {bool viaHint = false}) {
    final e = [...entries]..[i] = d;
    final nt = Map<int, List<int>>.of(notes)..remove(i);
    for (final j in peersOf(size, i)) {
      final list = nt[j];
      if (list != null && list.contains(d)) {
        final rest = list.where((v) => v != d).toList();
        if (rest.isEmpty) {
          nt.remove(j);
        } else {
          nt[j] = rest;
        }
      }
    }
    var solved = true;
    for (var k = 0; k < e.length; k++) {
      if ((givens[k] != 0 ? givens[k] : e[k]) != solution[k]) {
        solved = false;
        break;
      }
    }
    return copyWith(
      entries: e,
      notes: nt,
      hints: viaHint ? () => hints! - 1 : null,
      history: _pushed,
      status: solved ? GameStatus.solved : GameStatus.play,
      paused: solved ? false : null,
      notesMode: solved ? false : null,
    );
  }

  /// A key press: a digit in the selected cell, or a note in notes mode.
  Game input(int d) {
    final i = selected;
    if (i == null || !isPlaying || paused || givens[i] != 0 || d < 1 || d > size) return this;
    if (notesMode) {
      if (entries[i] != 0) return this;
      final cur = [...?notes[i]];
      if (cur.contains(d)) {
        cur.remove(d);
      } else {
        cur
          ..add(d)
          ..sort();
      }
      final nt = Map<int, List<int>>.of(notes);
      if (cur.isEmpty) {
        nt.remove(i);
      } else {
        nt[i] = cur;
      }
      return copyWith(notes: nt, history: _pushed);
    }
    if (entries[i] == d) return this;
    return _place(i, d);
  }

  Game erase() {
    final i = selected;
    if (i == null || !isPlaying || paused || givens[i] != 0 || (entries[i] == 0 && notes[i] == null)) return this;
    final e = [...entries]..[i] = 0;
    final nt = Map<int, List<int>>.of(notes)..remove(i);
    return copyWith(entries: e, notes: nt, history: _pushed);
  }

  Game undo() {
    if (history.isEmpty || !isPlaying || paused) return this;
    final last = history.last;
    return copyWith(entries: last.entries, notes: last.notes, history: history.sublist(0, history.length - 1));
  }

  /// Puts the right symbol in the selected cell, or in the first cell that is
  /// empty or wrong when the selected one is a given or already right.
  Game hint() {
    if (hints == null || hints == 0 || !isPlaying || paused) return this;
    var i = selected;
    if (i == null || givens[i] != 0 || entries[i] == solution[i]) {
      i = null;
      for (var q = 0; q < size * size; q++) {
        if (givens[q] == 0 && entries[q] != solution[q]) {
          i = q;
          break;
        }
      }
      if (i == null) return this;
    }
    final target = i;
    return _place(target, solution[target], viaHint: true).copyWith(selected: () => target);
  }

  Game toggleNotes() => isPlaying && !paused ? copyWith(notesMode: !notesMode) : this;

  Game togglePause() => isPlaying ? copyWith(paused: !paused, loupe: paused ? null : false) : this;

  Game pause() => isPlaying && !paused ? copyWith(paused: true, loupe: false) : this;

  Game toggleLoupe() => isPlaying && !paused ? copyWith(loupe: !loupe) : this;

  /// One second of play. A countdown ends the game at zero.
  Game tick() {
    if (!isPlaying || paused) return this;
    final t = elapsed + 1;
    if (rules.timer == TimerMode.down && t >= rules.limit * 60) {
      return copyWith(elapsed: rules.limit * 60, status: GameStatus.over, paused: false, loupe: false);
    }
    return copyWith(elapsed: t);
  }

  /// The same puzzle from the start, with the same rules.
  Game restart() => Game.start(
    id: id,
    rules: rules,
    givens: cellsToString(givens),
    solution: cellsToString(solution),
    fingerprint: fingerprint,
    day: day,
    now: createdAt,
  );

  // ---------------- storage ----------------

  Map<String, Object?> toJson() => {
    'id': id,
    'rules': rules.toJson(),
    'givens': cellsToString(givens),
    'solution': cellsToString(solution),
    'fingerprint': fingerprint,
    'entries': cellsToString(entries),
    'notes': {for (final e in notes.entries) '${e.key}': cellsToString(e.value)},
    'selected': selected,
    'notesMode': notesMode,
    'paused': paused,
    'hints': hints,
    'elapsed': elapsed,
    'status': status.name,
    'createdAt': createdAt.toIso8601String(),
    if (day != null) 'day': day,
    // undo survives a restart of the app, up to the last 100 moves
    'history': [
      for (final s in history.length > 100 ? history.sublist(history.length - 100) : history)
        {
          'e': cellsToString(s.entries),
          'n': {for (final e in s.notes.entries) '${e.key}': cellsToString(e.value)},
        },
    ],
  };

  static Map<int, List<int>> _notesFrom(Object? j) => {
    for (final e in ((j as Map?) ?? const {}).entries) int.parse(e.key as String): parseCells(e.value as String),
  };

  factory Game.fromJson(Map<String, Object?> j) => Game(
    id: j['id'] as String,
    rules: Rules.fromJson((j['rules'] as Map).cast<String, Object?>()),
    givens: parseCells(j['givens'] as String),
    solution: parseCells(j['solution'] as String),
    fingerprint: j['fingerprint'] as String? ?? '',
    entries: parseCells(j['entries'] as String),
    notes: _notesFrom(j['notes']),
    selected: j['selected'] as int?,
    notesMode: j['notesMode'] as bool? ?? false,
    paused: j['paused'] as bool? ?? false,
    loupe: false,
    hints: j['hints'] as int?,
    history: [
      for (final s in (j['history'] as List?) ?? const [])
        Snapshot(parseCells((s as Map)['e'] as String), _notesFrom(s['n'])),
    ],
    elapsed: j['elapsed'] as int? ?? 0,
    status: GameStatus.values.asNameMap()[j['status']] ?? GameStatus.play,
    createdAt: DateTime.tryParse(j['createdAt'] as String? ?? '') ?? DateTime.now().toUtc(),
    day: j['day'] as String?,
  );

  /// A finished game is kept without its undo history.
  Game get compact => isPlaying || history.isEmpty ? this : copyWith(history: const []);
}
