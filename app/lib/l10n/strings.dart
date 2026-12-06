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
  final List<String> months, monthsOf, shortMonths, weekdays, weekShort;
  final String Function(int d, int m) dayMonth; // m 1–12
  final String archive, stats, tutorial, sections, prevMonth, nextMonth, closeTutorial;
  final String solve, view, started, streak, bestStreak, best, average;
  final String Function(String s) averageLine;
  final String timeByDay, chartCaption;
  final String Function(String name, int n, String? best) levelStat;
  final Map<String, String> dayStates;
  final String today, todayLabel, notSolvedDay;
  final String Function(int d, int m) opens;
  final String tutorialDone, done, next, correct, playSmall, rule, lessonBoard, solvedLesson, noFit;
  final String Function(int i, int n) stepOf;
  final String Function(int d, String where) already;
  final Map<String, String> where;
  final List<(String, String)> lessons;
  final String continueGame;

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
    required this.months,
    required this.monthsOf,
    required this.shortMonths,
    required this.weekdays,
    required this.weekShort,
    required this.dayMonth,
    required this.archive,
    required this.stats,
    required this.tutorial,
    required this.sections,
    required this.prevMonth,
    required this.nextMonth,
    required this.closeTutorial,
    required this.solve,
    required this.view,
    required this.started,
    required this.streak,
    required this.bestStreak,
    required this.best,
    required this.average,
    required this.averageLine,
    required this.timeByDay,
    required this.chartCaption,
    required this.levelStat,
    required this.dayStates,
    required this.today,
    required this.todayLabel,
    required this.notSolvedDay,
    required this.opens,
    required this.tutorialDone,
    required this.done,
    required this.next,
    required this.correct,
    required this.playSmall,
    required this.rule,
    required this.lessonBoard,
    required this.solvedLesson,
    required this.noFit,
    required this.stepOf,
    required this.already,
    required this.where,
    required this.lessons,
    required this.continueGame,
  });

  String levelName(int level) => levels[(level - 1).clamp(0, 3)];

  static Strings of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<StringsScope>()?.strings ?? ru;

  static Strings forLang(Lang l) => l == Lang.en ? en : ru;

  static const _ruOf = [
    'января',
    'февраля',
    'марта',
    'апреля',
    'мая',
    'июня',
    'июля',
    'августа',
    'сентября',
    'октября',
    'ноября',
    'декабря',
  ];
  static const _en = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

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
    months: const [
      'Январь',
      'Февраль',
      'Март',
      'Апрель',
      'Май',
      'Июнь',
      'Июль',
      'Август',
      'Сентябрь',
      'Октябрь',
      'Ноябрь',
      'Декабрь',
    ],
    monthsOf: _ruOf,
    shortMonths: const ['янв', 'фев', 'мар', 'апр', 'мая', 'июн', 'июл', 'авг', 'сен', 'окт', 'ноя', 'дек'],
    weekdays: const ['Понедельник', 'Вторник', 'Среда', 'Четверг', 'Пятница', 'Суббота', 'Воскресенье'],
    weekShort: const ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'],
    dayMonth: (d, m) => '$d ${_ruOf[m - 1]}',
    archive: 'Архив',
    stats: 'Статистика',
    tutorial: 'Обучение',
    sections: 'Разделы',
    prevMonth: 'Предыдущий месяц',
    nextMonth: 'Следующий месяц',
    closeTutorial: 'Закрыть обучение',
    solve: 'Решить',
    view: 'Посмотреть',
    started: 'Начато',
    streak: 'Серия',
    bestStreak: 'Лучшая серия',
    best: 'Лучшее',
    average: 'Среднее',
    averageLine: (s) => 'линия — среднее $s',
    timeByDay: 'Время по дням',
    chartCaption: 'Головоломка дня · 14 дней',
    levelStat: (name, n, best) => '$name: решено $n${best != null ? ', лучшее $best' : ''}',
    dayStates: const {'solved': 'решено', 'progress': 'начато', 'missed': 'не решена', 'future': 'ещё закрыта'},
    today: 'сегодня',
    todayLabel: 'Сегодня',
    notSolvedDay: 'Не решена',
    opens: (d, m) => 'Откроется $d ${_ruOf[m - 1]}',
    tutorialDone: 'Обучение пройдено',
    stepOf: (i, n) => 'Шаг $i из $n',
    done: 'Готово',
    next: 'Дальше',
    correct: 'Верно',
    playSmall: 'Сыграть 4 × 4',
    rule:
        'Знак не повторяется в строке, столбце и блоке — это всё правило. На любом поле, от 4 × 4 до 26 × 26, оно то же.',
    lessonBoard: 'Поле урока',
    solvedLesson: 'Решённое поле урока',
    already: (d, where) => '$d уже есть $where',
    where: const {'row': 'в этой строке', 'col': 'в этом столбце', 'box': 'в этом квадрате'},
    noFit: 'Не подходит: проверьте строку, столбец и квадрат',
    lessons: const [
      ('Строка', 'В каждой строке цифры от 1 до 4 стоят по одному разу. Какой не хватает?'),
      ('Столбец', 'В столбце то же правило: каждая цифра — один раз. Найдите недостающую.'),
      ('Квадрат', 'Квадрат 2 × 2 тоже собирает все цифры от 1 до 4. Какой в нём нет?'),
      ('Вместе', 'Строка, столбец и квадрат вместе оставляют одну цифру. Какую?'),
    ],
    continueGame: 'Продолжить',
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
    months: _en,
    monthsOf: _en,
    shortMonths: const ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'],
    weekdays: const ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'],
    weekShort: const ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'],
    dayMonth: (d, m) => '${_en[m - 1]} $d',
    archive: 'Archive',
    stats: 'Statistics',
    tutorial: 'Tutorial',
    sections: 'Sections',
    prevMonth: 'Previous month',
    nextMonth: 'Next month',
    closeTutorial: 'Close tutorial',
    solve: 'Solve',
    view: 'View',
    started: 'Started',
    streak: 'Streak',
    bestStreak: 'Best streak',
    best: 'Best',
    average: 'Average',
    averageLine: (s) => 'line — average $s',
    timeByDay: 'Time by day',
    chartCaption: 'Daily puzzle · 14 days',
    levelStat: (name, n, best) => '$name: solved $n${best != null ? ', best $best' : ''}',
    dayStates: const {'solved': 'solved', 'progress': 'started', 'missed': 'not solved', 'future': 'not open yet'},
    today: 'today',
    todayLabel: 'Today',
    notSolvedDay: 'Not solved',
    opens: (d, m) => 'Opens ${_en[m - 1]} $d',
    tutorialDone: 'Tutorial complete',
    stepOf: (i, n) => 'Step $i of $n',
    done: 'Done',
    next: 'Next',
    correct: 'Correct',
    playSmall: 'Play 4 × 4',
    rule:
        'No symbol repeats in a row, a column or a box — that is the whole rule. It holds on every board, from 4 × 4 to 26 × 26.',
    lessonBoard: 'Lesson board',
    solvedLesson: 'Solved lesson board',
    already: (d, where) => '$d is already $where',
    where: const {'row': 'in this row', 'col': 'in this column', 'box': 'in this box'},
    noFit: 'Doesn’t fit: check the row, the column and the box',
    lessons: const [
      ('Row', 'Each row holds the digits 1 to 4 once each. Which one is missing?'),
      ('Column', 'A column follows the same rule: every digit once. Find the missing one.'),
      ('Box', 'The 2 × 2 box also gathers every digit from 1 to 4. Which one is not in it?'),
      ('Together', 'The row, the column and the box together leave one digit. Which one?'),
    ],
    continueGame: 'Continue',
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
