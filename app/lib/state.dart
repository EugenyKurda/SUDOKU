// App state with Riverpod: settings, the new-game choice and the game in play.
// Every change is written to the phone at once; nothing goes to the cloud yet.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/storage.dart';
import 'game/game.dart';
import 'game/puzzle_source.dart';

/// Opened in main() before the first frame and handed in with an override.
final storageProvider = Provider<Storage>((ref) => throw UnimplementedError('override storageProvider'));

final puzzleSourceProvider = Provider<PuzzleSource>((ref) {
  final storage = ref.watch(storageProvider);
  return PuzzleSource(history: storage.readHistory, remember: storage.addToHistory);
});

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

/// The game in play, or the last finished one; null before the first game.
class GameNotifier extends Notifier<Game?> {
  @override
  Game? build() => ref.read(storageProvider).readGame();

  void _set(Game? g) {
    if (identical(g, state)) return;
    state = g;
    ref.read(storageProvider).writeGame(g);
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
    if (next.elapsed % 5 == 0 || !next.isPlaying) ref.read(storageProvider).writeGame(next);
  }
}

final gameProvider = NotifierProvider<GameNotifier, Game?>(GameNotifier.new);
