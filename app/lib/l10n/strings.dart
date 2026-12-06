// Every word of the interface in Russian and English, taken from `Sudoku.text`
// in design-system/components/bundle.js: same keys, phrases with numbers are
// functions. Russian is the main language.
import 'package:flutter/widgets.dart';

enum Lang { ru, en }

class Strings {
  final Lang lang;
  final String langName, language;
  final String app, tagline, musicTitle;
  final List<String> levels; // index 0 = level 1
  final String back, music, settings, share, pause, resume, loupe;
  final String daily, newGame, start, carryOn, startOver, toHome;
  final String board, level, time, timeLeft, limit, hints, solved, notSolved, filled;
  final String given, marks, empty, paused, hiddenPaused;
  final String Function(int r, int c) rowCol;
  final String Function(String s) allPlaced;
  final String tools, undo, erase, notes;
  final String Function(int n) hintLeft;
  final String stopwatch, countdown, noTimer, withHints, noHints;
  final String Function(int m) minutes;
  final String theme, paper, lacquer, auto, silence;
  final String puzzleSolved, solvedBoard, gameOver, timeUp;
  final String dealing;

  const Strings({
    required this.lang,
    required this.langName,
    required this.language,
    required this.app,
    required this.tagline,
    required this.musicTitle,
    required this.levels,
    required this.back,
    required this.music,
    required this.settings,
    required this.share,
    required this.pause,
    required this.resume,
    required this.loupe,
    required this.daily,
    required this.newGame,
    required this.start,
    required this.carryOn,
    required this.startOver,
    required this.toHome,
    required this.board,
    required this.level,
    required this.time,
    required this.timeLeft,
    required this.limit,
    required this.hints,
    required this.solved,
    required this.notSolved,
    required this.filled,
    required this.given,
    required this.marks,
    required this.empty,
    required this.paused,
    required this.hiddenPaused,
    required this.rowCol,
    required this.allPlaced,
    required this.tools,
    required this.undo,
    required this.erase,
    required this.notes,
    required this.hintLeft,
    required this.stopwatch,
    required this.countdown,
    required this.noTimer,
    required this.withHints,
    required this.noHints,
    required this.minutes,
    required this.theme,
    required this.paper,
    required this.lacquer,
    required this.auto,
    required this.silence,
    required this.puzzleSolved,
    required this.solvedBoard,
    required this.gameOver,
    required this.timeUp,
    required this.dealing,
  });

  String levelName(int level) => levels[(level - 1).clamp(0, 3)];

  static Strings of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<StringsScope>()?.strings ?? ru;

  static Strings forLang(Lang l) => l == Lang.en ? en : ru;

  static final ru = Strings(
    lang: Lang.ru,
    langName: 'Русский',
    language: 'Язык',
    app: 'Судоку',
    tagline: 'Цифры должны оставаться одинокими.',
    musicTitle: 'Тихий сад',
    levels: const ['Лёгкий', 'Средний', 'Сложный', 'Мастер'],
    back: 'Назад',
    music: 'Музыка',
    settings: 'Настройки',
    share: 'Поделиться',
    pause: 'Пауза',
    resume: 'Продолжить',
    loupe: 'Лупа',
    daily: 'Головоломка дня',
    newGame: 'Новая игра',
    start: 'Начать',
    carryOn: 'Продолжить',
    startOver: 'Начать заново',
    toHome: 'На главный экран',
    board: 'Поле',
    level: 'Уровень',
    time: 'Время',
    timeLeft: 'Осталось',
    limit: 'Лимит',
    hints: 'Подсказки',
    solved: 'Решено',
    notSolved: 'Не решено',
    filled: 'Заполнено',
    given: 'условие',
    marks: 'пометки',
    empty: 'пусто',
    paused: 'Пауза',
    hiddenPaused: 'Скрыто на паузе',
    rowCol: (r, c) => 'Строка $r, столбец $c',
    allPlaced: (s) => '$s — все на поле',
    tools: 'Инструменты',
    undo: 'Отменить',
    erase: 'Стереть',
    notes: 'Заметки',
    hintLeft: (n) => 'Подсказка · $n',
    stopwatch: 'Секундомер',
    countdown: 'На время',
    noTimer: 'Без времени',
    withHints: 'С подсказками',
    noHints: 'Без подсказок',
    minutes: (m) => '$m мин',
    theme: 'Тема',
    paper: 'Бумага',
    lacquer: 'Лак',
    auto: 'Авто',
    silence: 'Тишина',
    puzzleSolved: 'Головоломка решена',
    solvedBoard: 'Решённое поле',
    gameOver: 'Партия окончена',
    timeUp: 'Время вышло',
    dealing: 'Головоломка готовится',
  );

  static final en = Strings(
    lang: Lang.en,
    langName: 'English',
    language: 'Language',
    app: 'Sudoku',
    tagline: 'Digits must remain single.',
    musicTitle: 'Quiet Garden',
    levels: const ['Easy', 'Medium', 'Hard', 'Master'],
    back: 'Back',
    music: 'Music',
    settings: 'Settings',
    share: 'Share',
    pause: 'Pause',
    resume: 'Resume',
    loupe: 'Zoom',
    daily: 'Daily puzzle',
    newGame: 'New game',
    start: 'Start',
    carryOn: 'Continue',
    startOver: 'Start over',
    toHome: 'Back to home',
    board: 'Board',
    level: 'Level',
    time: 'Time',
    timeLeft: 'Left',
    limit: 'Limit',
    hints: 'Hints',
    solved: 'Solved',
    notSolved: 'Not solved',
    filled: 'Filled',
    given: 'given',
    marks: 'notes',
    empty: 'empty',
    paused: 'Paused',
    hiddenPaused: 'Hidden while paused',
    rowCol: (r, c) => 'Row $r, column $c',
    allPlaced: (s) => '$s — all placed',
    tools: 'Tools',
    undo: 'Undo',
    erase: 'Erase',
    notes: 'Notes',
    hintLeft: (n) => 'Hint · $n',
    stopwatch: 'Stopwatch',
    countdown: 'Countdown',
    noTimer: 'No timer',
    withHints: 'With hints',
    noHints: 'No hints',
    minutes: (m) => '$m min',
    theme: 'Theme',
    paper: 'Paper',
    lacquer: 'Lacquer',
    auto: 'Auto',
    silence: 'Silence',
    puzzleSolved: 'Puzzle solved',
    solvedBoard: 'Solved board',
    gameOver: 'Game over',
    timeUp: 'Time’s up',
    dealing: 'Preparing the puzzle',
  );
}

class StringsScope extends InheritedWidget {
  final Strings strings;
  const StringsScope({super.key, required this.strings, required super.child});

  @override
  bool updateShouldNotify(StringsScope old) => old.strings.lang != strings.lang;
}

/// 754 → "12:34", 3725 → "1:02:05".
String clockText(int seconds) {
  final s = seconds < 0 ? 0 : seconds;
  final h = s ~/ 3600, m = (s ~/ 60) % 60, r = s % 60;
  final mm = '${m.toString().padLeft(2, '0')}:${r.toString().padLeft(2, '0')}';
  return h > 0 ? '$h:$mm' : mm;
}

String sizeLabel(int n) => '$n × $n';

/// One glyph per cell: digits up to 9, Latin capitals from 10 × 10.
String symbol(int v, int n) => n > 9 ? String.fromCharCode(64 + v) : '$v';
