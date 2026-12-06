// App state with Riverpod: settings, the new-game choice, the game in play,
// the daily puzzles by date and the record. Every change is written to the
// phone at once; nothing goes to the cloud yet.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'daily/day.dart';
import 'data/stats.dart';
import 'data/storage.dart';
import 'game/game.dart';
import 'game/puzzle_source.dart';
import 'music/music_player.dart';

/// Opened in main() before the first frame and handed in with an override.
final storageProvider = Provider<Storage>((ref) => throw UnimplementedError('override storageProvider'));

final puzzleSourceProvider = Provider<PuzzleSource>((ref) {
  final storage = ref.watch(storageProvider);
  return PuzzleSource(history: storage.readHistory, remember: storage.addToHistory);
});

/// The app's one music player; tests hand in a silent one.
final musicPlayerProvider = Provider<MusicPlayer>((ref) => SoloudPlayer());

/// The time now; tests set their own day.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Today in the player's time zone. [TodayNotifier.refresh] turns the page at midnight
/// and when the app comes back to the front.
class TodayNotifier extends Notifier<Day> {
  @override
  Day build() => Day.of(ref.read(clockProvider)());

  void refresh() {
    final d = Day.of(ref.read(clockProvider)());
    if (d != state) state = d;
  }
}

final todayProvider = NotifierProvider<TodayNotifier, Day>(TodayNotifier.new);

final dailyGeneratorProvider = Provider<DailyGenerator>((ref) => dailyPuzzle);

/// Daily puzzles started, by date: in progress or solved.
class DayGamesNotifier extends Notifier<Map<String, Game>> {
  @override
  Map<String, Game> build() => ref.read(storageProvider).readDayGames();

  void put(Game g, {bool write = true}) {
    state = {...state, g.day!: g};
    if (write) ref.read(storageProvider).writeDayGame(g);
  }
}

final dayGamesProvider = NotifierProvider<DayGamesNotifier, Map<String, Game>>(DayGamesNotifier.new);

class Record {
  final List<Finished> log;
  final Set<String> onTime;
  const Record(this.log, this.onTime);
}

/// Every solved game and the days solved on their own day.
class RecordNotifier extends Notifier<Record> {
  @override
  Record build() {
    final s = ref.read(storageProvider);
    return Record(s.readLog(), s.readOnTime());
  }

  void solved(Game g) {
    final now = ref.read(clockProvider)();
    final f = Finished.of(g, now.toUtc());
    final storage = ref.read(storageProvider);
    storage.addToLog(f);
    // a streak counts only a day solved on its day; the archive goes to "solved" alone
    final onTime = g.day != null && g.day == Day.of(now).key;
    if (onTime) storage.addOnTime(g.day!);
    state = Record([...state.log, f], onTime ? {...state.onTime, g.day!} : state.onTime);
  }
}

final recordProvider = NotifierProvider<RecordNotifier, Record>(RecordNotifier.new);

final statsProvider = Provider<Stats>((ref) {
  final r = ref.watch(recordProvider);
  return Stats.from(r.log, r.onTime, ref.watch(todayProvider));
});

/// Whether the tutorial has been opened once: it opens by itself at the first start.
final tutorialSeenProvider = Provider<bool>((ref) => ref.watch(storageProvider).tutorialSeen);

class SettingsNotifier extends Notifier<Settings> {
  @override
  Settings build() => ref.read(storageProvider).readSettings();

  void update(Settings s) {
    state = s;
    ref.read(storageProvider).writeSettings(s);
  }

  void toggleMusic() => update(state.copyWith(music: !state.music));
}

final settingsProvider = NotifierProvider<SettingsNotifier, Settings>(SettingsNotifier.new);

/// The new game screen opens on the last choice.
class ChoiceNotifier extends Notifier<Rules> {
  @override
  Rules build() => ref.read(storageProvider).readChoice();

  void update(Rules r) {
    state = r;
    ref.read(storageProvider).writeChoice(r);
  }
}

final choiceProvider = NotifierProvider<ChoiceNotifier, Rules>(ChoiceNotifier.new);

/// The game on screen: a new game or a daily puzzle. At launch, the last new game.
/// A new game is kept in its own slot, each daily puzzle under its date.
class GameNotifier extends Notifier<Game?> {
  @override
  Game? build() => ref.read(storageProvider).readGame();

  /// The new game kept in its slot, while the daily puzzle may be on screen.
  Game? get savedNew => state != null && !state!.isDaily ? state : ref.read(storageProvider).readGame();

  void _persist(Game g, {bool write = true}) {
    if (g.isDaily) {
      ref.read(dayGamesProvider.notifier).put(g, write: write);
    } else if (write) {
      ref.read(storageProvider).writeGame(g);
    }
  }

  void _set(Game? g) {
    final prev = state;
    if (identical(g, prev)) return;
    state = g;
    if (g == null) {
      ref.read(storageProvider).writeGame(null);
      return;
    }
    _persist(g);
    if (g.status == GameStatus.solved && prev != null && prev.id == g.id && prev.status == GameStatus.play) {
      ref.read(recordProvider.notifier).solved(g);
    }
  }

  /// Puts a kept game on screen: a new game from its slot or a day from the archive.
  void open(Game g) => state = g;

  /// The daily puzzle of [d]: the one already started, or a fresh one from its seed.
  Future<Game> openDay(Day d) async {
    final kept = ref.read(dayGamesProvider)[d.key];
    if (kept != null) {
      state = kept;
      return kept;
    }
    final p = await ref.read(dailyGeneratorProvider)(d);
    final g = Game.start(
      id: 'day-${d.key}',
      rules: dailyRules(d),
      givens: p.givens,
      solution: p.solution,
      fingerprint: fingerprintOf(9, p.givens),
      day: d.key,
    );
    _set(g);
    return g;
  }

  /// Deals a fresh puzzle by these rules and starts the game.
  Future<Game> startNew(Rules rules) async {
    final dealt = await ref.read(puzzleSourceProvider).deal(rules.size, rules.level);
    final g = Game.start(
      id: dealt.fingerprint.substring(0, 16) + DateTime.now().microsecondsSinceEpoch.toRadixString(36),
      rules: rules,
      givens: dealt.puzzle.givens,
      solution: dealt.puzzle.solution,
      fingerprint: dealt.fingerprint,
    );
    _set(g);
    return g;
  }

  void apply(Game Function(Game g) move) {
    final g = state;
    if (g != null) _set(move(g));
  }

  void select(int i) => apply((g) => g.select(i));
  void input(int d) => apply((g) => g.input(d));
  void erase() => apply((g) => g.erase());
  void undo() => apply((g) => g.undo());
  void hint() => apply((g) => g.hint());
  void toggleNotes() => apply((g) => g.toggleNotes());
  void togglePause() => apply((g) => g.togglePause());
  void pause() => apply((g) => g.pause());
  void toggleLoupe() => apply((g) => g.toggleLoupe());
  void restart() => apply((g) => g.restart());

  /// Ticks are kept in memory and written to the phone every 5 seconds.
  void tick() {
    final g = state;
    if (g == null) return;
    final next = g.tick();
    if (identical(next, g)) return;
    state = next;
    _persist(next, write: next.elapsed % 5 == 0 || !next.isPlaying);
  }
}

final gameProvider = NotifierProvider<GameNotifier, Game?>(GameNotifier.new);
