// What the phone keeps between launches: settings, the last new-game choice,
// the game in progress and the history of dealt puzzles. A small key-value
// store is enough for phase 1; the local database (drift) and the cloud copy
// come with sync.
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../game/game.dart';
import '../l10n/strings.dart';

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
}
