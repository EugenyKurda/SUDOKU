// What the phone keeps between launches: settings, the last new-game choice,
// the game in progress, the daily puzzles by date, the record of solved games
// and the history of dealt puzzles. A small key-value
// store is enough for phase 1; the local database (drift) and the cloud copy
// come with sync.
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../game/game.dart';
import '../l10n/strings.dart';
import 'stats.dart';

enum ThemeChoice { paper, lacquer, auto }

class Settings {
  final ThemeChoice theme;

  /// null until the player picks one: then the phone's language is used.
  final Lang? lang;
  final bool music;
  const Settings({this.theme = ThemeChoice.paper, this.lang, this.music = true});

  Settings copyWith({ThemeChoice? theme, Lang? Function()? lang, bool? music}) =>
      Settings(theme: theme ?? this.theme, lang: lang != null ? lang() : this.lang, music: music ?? this.music);
}

class Storage {
  final SharedPreferences _p;
  Storage(this._p);

  static Future<Storage> open() async => Storage(await SharedPreferences.getInstance());

  static const _theme = 'settings.theme', _lang = 'settings.lang', _music = 'settings.music';
  static const _choice = 'newgame.choice', _game = 'game.current', _history = 'history.fingerprints';
  static const _dayPrefix = 'day.', _log = 'stats.log', _onTime = 'stats.onTime', _tutorial = 'tutorial.seen';

  Settings readSettings() => Settings(
    theme: ThemeChoice.values.asNameMap()[_p.getString(_theme)] ?? ThemeChoice.paper,
    lang: Lang.values.asNameMap()[_p.getString(_lang)],
    music: _p.getBool(_music) ?? true,
  );

  Future<void> writeSettings(Settings s) async {
    await _p.setString(_theme, s.theme.name);
    if (s.lang == null) {
      await _p.remove(_lang);
    } else {
      await _p.setString(_lang, s.lang!.name);
    }
    await _p.setBool(_music, s.music);
  }

  Rules readChoice() {
    final raw = _p.getString(_choice);
    if (raw == null) return const Rules();
    try {
      return Rules.fromJson((jsonDecode(raw) as Map).cast<String, Object?>());
    } catch (_) {
      return const Rules();
    }
  }

  Future<void> writeChoice(Rules r) => _p.setString(_choice, jsonEncode(r.toJson()));

  Game? readGame() {
    final raw = _p.getString(_game);
    if (raw == null) return null;
    try {
      return Game.fromJson((jsonDecode(raw) as Map).cast<String, Object?>());
    } catch (_) {
      return null; // an unreadable game is dropped, not a crash
    }
  }

  Future<void> writeGame(Game? g) => g == null ? _p.remove(_game) : _p.setString(_game, jsonEncode(g.toJson()));

  Set<String> readHistory() => (_p.getStringList(_history) ?? const []).toSet();

  Future<void> addToHistory(String fingerprint) async {
    final list = _p.getStringList(_history) ?? <String>[];
    if (list.contains(fingerprint)) return;
    await _p.setStringList(_history, [...list, fingerprint]);
  }

  // ---------------- daily puzzles: one key per date ----------------

  Map<String, Game> readDayGames() {
    final out = <String, Game>{};
    for (final k in _p.getKeys()) {
      if (!k.startsWith(_dayPrefix)) continue;
      try {
        final g = Game.fromJson((jsonDecode(_p.getString(k)!) as Map).cast<String, Object?>());
        if (g.day != null) out[g.day!] = g;
      } catch (_) {
        // an unreadable day is dropped: it can be played again
      }
    }
    return out;
  }

  Future<void> writeDayGame(Game g) => _p.setString('$_dayPrefix${g.day}', jsonEncode(g.compact.toJson()));

  // ---------------- the record ----------------

  List<Finished> readLog() {
    final out = <Finished>[];
    for (final raw in _p.getStringList(_log) ?? const <String>[]) {
      try {
        out.add(Finished.fromJson((jsonDecode(raw) as Map).cast<String, Object?>()));
      } catch (_) {}
    }
    return out;
  }

  Future<void> addToLog(Finished f) => _p.setStringList(_log, [...?_p.getStringList(_log), jsonEncode(f.toJson())]);

  Set<String> readOnTime() => (_p.getStringList(_onTime) ?? const []).toSet();

  Future<void> addOnTime(String day) async {
    final list = _p.getStringList(_onTime) ?? <String>[];
    if (!list.contains(day)) await _p.setStringList(_onTime, [...list, day]);
  }

  bool get tutorialSeen => _p.getBool(_tutorial) ?? false;
  Future<void> markTutorialSeen() => _p.setBool(_tutorial, true);
}
