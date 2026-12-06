/* @ds-bundle: {"format":4,"namespace":"Sudoku","components":[{"name":"SplashScreen"},{"name":"HomeScreen"},{"name":"NewGameScreen"},{"name":"GameScreen"},{"name":"SolvedScreen"},{"name":"OverScreen"},{"name":"CalendarScreen"},{"name":"StatsScreen"},{"name":"SettingsScreen"},{"name":"TutorialScreen"},{"name":"DayCard"},{"name":"LevelPicker"},{"name":"MonthGrid"},{"name":"TimeChart"},{"name":"Segmented"},{"name":"Music"},{"name":"MusicToggle"},{"name":"Board"},{"name":"Cell"},{"name":"NumberPad"},{"name":"ToolBar"},{"name":"ToolButton"},{"name":"GameHeader"},{"name":"Seal"},{"name":"Difficulty"},{"name":"Timer"},{"name":"Icon"},{"name":"Button"},{"name":"Language"}]} */
(function () {
  'use strict';

  function h() {
    var React = window.React;
    return React.createElement.apply(React, arguments);
  }
  function cx() {
    var out = [];
    for (var i = 0; i < arguments.length; i++) if (arguments[i]) out.push(arguments[i]);
    return out.join(' ');
  }
  function useState(initial) { return window.React.useState(initial); }
  function merge(a, b) { var o = {}, k; for (k in a) o[k] = a[k]; for (k in b) o[k] = b[k]; return o; }

  /* ── Language: Russian (the default) or English. The app sets it once, <Language lang="en"> at its
     root, and every component reads it, so no screen takes the language as a prop. The same words
     are exported as Sudoku.text for an app that draws its own screens ── */
  var RU_MONTHS = ['Январь', 'Февраль', 'Март', 'Апрель', 'Май', 'Июнь', 'Июль', 'Август', 'Сентябрь', 'Октябрь', 'Ноябрь', 'Декабрь'];
  var RU_MONTHS_OF = ['января', 'февраля', 'марта', 'апреля', 'мая', 'июня', 'июля', 'августа', 'сентября', 'октября', 'ноября', 'декабря'];
  var EN_MONTHS = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
  var TEXT = {
    ru: {
      lang: 'ru', langName: 'Русский', language: 'Язык',
      app: 'Судоку', loading: 'Судоку загружается', tagline: 'Цифры должны оставаться одинокими.', musicTitle: 'Тихий сад',
      levels: { 1: 'Лёгкий', 2: 'Средний', 3: 'Сложный', 4: 'Мастер' },
      months: RU_MONTHS,
      weekdays: ['Понедельник', 'Вторник', 'Среда', 'Четверг', 'Пятница', 'Суббота', 'Воскресенье'],
      weekShort: ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'],
      dayMonth: function (d, m) { return d + ' ' + RU_MONTHS_OF[m]; },
      /* the bars */
      back: 'Назад', music: 'Музыка', archive: 'Архив', settings: 'Настройки', stats: 'Статистика', tutorial: 'Обучение', sections: 'Разделы',
      share: 'Поделиться', pause: 'Пауза', resume: 'Продолжить', loupe: 'Лупа',
      prevMonth: 'Предыдущий месяц', nextMonth: 'Следующий месяц', closeTutorial: 'Закрыть обучение',
      /* games and buttons */
      daily: 'Головоломка дня', newGame: 'Новая игра',
      start: 'Начать', carryOn: 'Продолжить', startOver: 'Начать заново', toHome: 'На главный экран', solve: 'Решить', view: 'Посмотреть',
      /* terms */
      board: 'Поле', level: 'Уровень', time: 'Время', timeLeft: 'Осталось', limit: 'Лимит',
      hints: 'Подсказки', solved: 'Решено', started: 'Начато', notSolved: 'Не решено', filled: 'Заполнено',
      streak: 'Серия', bestStreak: 'Лучшая серия', best: 'Лучшее', average: 'Среднее',
      /* the board and the keys */
      rowCol: function (r, c) { return 'Строка ' + r + ', столбец ' + c; },
      given: 'условие', marks: 'пометки', empty: 'пусто', hiddenPaused: 'Скрыто на паузе', paused: 'Пауза',
      boardOf: function (s) { return 'Поле ' + s; },
      digits: 'Цифры', letters: 'Буквы', allPlaced: function (s) { return s + ' — все на поле'; },
      tools: 'Инструменты', undo: 'Отменить', erase: 'Стереть', notes: 'Заметки', hintLeft: function (n) { return 'Подсказка · ' + n; },
      timeAt: function (s, paused) { return (paused ? 'Пауза, время ' : 'Время ') + s; },
      /* the new game and the settings */
      stopwatch: 'Секундомер', countdown: 'На время', noTimer: 'Без времени', minutes: function (m) { return m + ' мин'; },
      withHints: 'С подсказками', noHints: 'Без подсказок',
      theme: 'Тема', paper: 'Бумага', lacquer: 'Лак', auto: 'Авто', silence: 'Тишина',
      /* the end of a game */
      puzzleSolved: 'Головоломка решена', solvedBoard: 'Решённое поле',
      gameOver: 'Партия окончена', timeUp: 'Время вышло',
      /* statistics and the archive */
      inProgress: 'идёт', missed: 'пропущен', averageLine: function (s) { return 'линия — среднее ' + s; },
      timeByDay: 'Время по дням', chartCaption: 'Головоломка дня · 14 дней',
      levelStat: function (name, n, best) { return name + ': решено ' + n + (best ? ', лучшее ' + best : ''); },
      dayStates: { solved: 'решено', progress: 'начато', missed: 'не решена', future: 'ещё закрыта' },
      today: 'сегодня', todayLabel: 'Сегодня', notSolvedDay: 'Не решена',
      opens: function (d, m) { return 'Откроется ' + d + ' ' + RU_MONTHS_OF[m]; },
      /* the tutorial */
      tutorialDone: 'Обучение пройдено', stepOf: function (i, n) { return 'Шаг ' + i + ' из ' + n; },
      done: 'Готово', next: 'Дальше', correct: 'Верно', playSmall: 'Сыграть 4 × 4',
      rule: 'Знак не повторяется в строке, столбце и блоке — это всё правило. На любом поле, от 4 × 4 до 26 × 26, оно то же.',
      lessonBoard: 'Поле урока', solvedLesson: 'Решённое поле урока',
      already: function (d, where) { return d + ' уже есть ' + where; },
      where: { row: 'в этой строке', col: 'в этом столбце', box: 'в этом квадрате' },
      noFit: 'Не подходит: проверьте строку, столбец и квадрат',
      lessons: [
        { title: 'Строка', text: 'В каждой строке цифры от 1 до 4 стоят по одному разу. Какой не хватает?' },
        { title: 'Столбец', text: 'В столбце то же правило: каждая цифра — один раз. Найдите недостающую.' },
        { title: 'Квадрат', text: 'Квадрат 2 × 2 тоже собирает все цифры от 1 до 4. Какой в нём нет?' },
        { title: 'Вместе', text: 'Строка, столбец и квадрат вместе оставляют одну цифру. Какую?' }
      ]
    },
    en: {
      lang: 'en', langName: 'English', language: 'Language',
      app: 'Sudoku', loading: 'Sudoku is loading', tagline: 'Digits must remain single.', musicTitle: 'Quiet Garden',
      levels: { 1: 'Easy', 2: 'Medium', 3: 'Hard', 4: 'Master' },
      months: EN_MONTHS,
      weekdays: ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'],
      weekShort: ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'],
      dayMonth: function (d, m) { return EN_MONTHS[m] + ' ' + d; },
      back: 'Back', music: 'Music', archive: 'Archive', settings: 'Settings', stats: 'Statistics', tutorial: 'Tutorial', sections: 'Sections',
      share: 'Share', pause: 'Pause', resume: 'Resume', loupe: 'Zoom',
      prevMonth: 'Previous month', nextMonth: 'Next month', closeTutorial: 'Close tutorial',
      daily: 'Daily puzzle', newGame: 'New game',
      start: 'Start', carryOn: 'Continue', startOver: 'Start over', toHome: 'Back to home', solve: 'Solve', view: 'View',
      board: 'Board', level: 'Level', time: 'Time', timeLeft: 'Left', limit: 'Limit',
      hints: 'Hints', solved: 'Solved', started: 'Started', notSolved: 'Not solved', filled: 'Filled',
      streak: 'Streak', bestStreak: 'Best streak', best: 'Best', average: 'Average',
      rowCol: function (r, c) { return 'Row ' + r + ', column ' + c; },
      given: 'given', marks: 'notes', empty: 'empty', hiddenPaused: 'Hidden while paused', paused: 'Paused',
      boardOf: function (s) { return 'Board ' + s; },
      digits: 'Digits', letters: 'Letters', allPlaced: function (s) { return s + ' — all placed'; },
      tools: 'Tools', undo: 'Undo', erase: 'Erase', notes: 'Notes', hintLeft: function (n) { return 'Hint · ' + n; },
      timeAt: function (s, paused) { return (paused ? 'Paused, time ' : 'Time ') + s; },
      stopwatch: 'Stopwatch', countdown: 'Countdown', noTimer: 'No timer', minutes: function (m) { return m + ' min'; },
      withHints: 'With hints', noHints: 'No hints',
      theme: 'Theme', paper: 'Paper', lacquer: 'Lacquer', auto: 'Auto', silence: 'Silence',
      puzzleSolved: 'Puzzle solved', solvedBoard: 'Solved board',
      gameOver: 'Game over', timeUp: 'Time’s up',
      inProgress: 'in progress', missed: 'missed', averageLine: function (s) { return 'line — average ' + s; },
      timeByDay: 'Time by day', chartCaption: 'Daily puzzle · 14 days',
      levelStat: function (name, n, best) { return name + ': solved ' + n + (best ? ', best ' + best : ''); },
      dayStates: { solved: 'solved', progress: 'started', missed: 'not solved', future: 'not open yet' },
      today: 'today', todayLabel: 'Today', notSolvedDay: 'Not solved',
      opens: function (d, m) { return 'Opens ' + EN_MONTHS[m] + ' ' + d; },
      tutorialDone: 'Tutorial complete', stepOf: function (i, n) { return 'Step ' + i + ' of ' + n; },
      done: 'Done', next: 'Next', correct: 'Correct', playSmall: 'Play 4 × 4',
      rule: 'No symbol repeats in a row, a column or a box — that is the whole rule. It holds on every board, from 4 × 4 to 26 × 26.',
      lessonBoard: 'Lesson board', solvedLesson: 'Solved lesson board',
      already: function (d, where) { return d + ' is already ' + where; },
      where: { row: 'in this row', col: 'in this column', box: 'in this box' },
      noFit: 'Doesn’t fit: check the row, the column and the box',
      lessons: [
        { title: 'Row', text: 'Each row holds the digits 1 to 4 once each. Which one is missing?' },
        { title: 'Column', text: 'A column follows the same rule: every digit once. Find the missing one.' },
        { title: 'Box', text: 'The 2 × 2 box also gathers every digit from 1 to 4. Which one is not in it?' },
        { title: 'Together', text: 'The row, the column and the box together leave one digit. Which one?' }
      ]
    }
  };
  var LANG = null;
  function langContext() { return LANG || (LANG = window.React.createContext('ru')); }
  function useText() { return TEXT[window.React.useContext(langContext())] || TEXT.ru; }
  function Language(p) { return h(langContext().Provider, { value: p.lang === 'en' ? 'en' : 'ru' }, p.children); }
  function isLevel(v) { return v === 1 || v === 2 || v === 3 || v === 4; }
  /* every size from 4 to 26 that splits into equal rectangular blocks: [rows, columns] of a block.
     Primes (5, 7, 11, 13, 17, 19, 23) have no such blocks; past 26 a cell would need two glyphs. */
  var BOX = {
    4: [2, 2], 6: [2, 3], 8: [2, 4], 9: [3, 3], 10: [2, 5], 12: [3, 4], 14: [2, 7], 15: [3, 5],
    16: [4, 4], 18: [3, 6], 20: [4, 5], 21: [3, 7], 22: [2, 11], 24: [4, 6], 25: [5, 5], 26: [2, 13]
  };
  var SIZES = [4, 6, 8, 9, 10, 12, 14, 15, 16, 18, 20, 21, 22, 24, 25, 26];

  function sizeOf(n) { n = n | 0; return BOX[n] ? n : 9; }
  function sizeLabel(n) { n = sizeOf(n); return n + ' × ' + n; }
  /* one glyph per cell: digits up to 9, Latin capitals from 10 (26 × 26 is the whole alphabet) */
  function symbol(v, n) { return sizeOf(n) > 9 ? String.fromCharCode(64 + v) : String(v); }
  function geo(n) {
    n = sizeOf(n);
    var br = BOX[n][0], bc = BOX[n][1], perRow = n / bc;
    function row(i) { return (i / n) | 0; }
    function col(i) { return i % n; }
    function box(i) { return ((row(i) / br) | 0) * perRow + ((col(i) / bc) | 0); }
    return {
      n: n, br: br, bc: bc, row: row, col: col, box: box,
      peer: function (a, b) { return row(a) === row(b) || col(a) === col(b) || box(a) === box(b); }
    };
  }

  /* n×n values from a string of base-36 characters (1–9, a–q; "0" or "." = empty) or an array */
  function digits(src, n) {
    n = sizeOf(n);
    var len = n * n, out = [];
    for (var i = 0; i < len; i++) out.push(0);
    if (!src) return out;
    if (typeof src === 'string') {
      for (var j = 0; j < len && j < src.length; j++) {
        var c = parseInt(src.charAt(j), 36);
        out[j] = c >= 1 && c <= n ? c : 0;
      }
      return out;
    }
    for (var k = 0; k < len; k++) out[k] = src[k] | 0;
    return out;
  }
  function has(list, v) { return !!list && list.indexOf(v) >= 0; }
  /* candidate marks: an array of values or a base-36 string */
  function noteValues(src) {
    if (!src) return [];
    if (Array.isArray(src)) return src.map(function (v) { return v | 0; });
    var out = [], s = String(src);
    for (var i = 0; i < s.length; i++) { var v = parseInt(s.charAt(i), 36); if (v) out.push(v); }
    return out;
  }
  /* the marks sit in a near-square grid: 2×2 for 4, 3×3 for 9, 4×4 for 16, 6×5 for 26 */
  function noteGrid(n) { var cols = Math.ceil(Math.sqrt(n)); return [cols, Math.ceil(n / cols)]; }
  function doneDigits(g, e, n) {
    var count = [];
    for (var k = 0; k <= n; k++) count.push(0);
    for (var i = 0; i < n * n; i++) {
      var v = g[i] || e[i];
      if (v) count[v]++;
    }
    var out = [];
    for (var d = 1; d <= n; d++) if (count[d] >= n) out.push(d);
    return out;
  }
  function clock(seconds) {
    var s = Math.max(0, Math.round(seconds) | 0);
    var hh = Math.floor(s / 3600), m = Math.floor(s / 60) % 60, r = s % 60;
    var mm = (m < 10 ? '0' : '') + m + ':' + (r < 10 ? '0' : '') + r;
    return hh ? hh + ':' + mm : mm;
  }
  /* the cell nearest the centre: (4, 4) on 9 × 9, (12, 12) on 26 × 26 */
  function centre(n) { var m = (n - 1) / 2 | 0; return m * n + m; }
  /* Monday = 0 */
  function weekdayIndex(y, m, d) { return (new Date(y, m, d).getDay() + 6) % 7; }
  function markRow(on, total) {
    var out = [];
    for (var i = 0; i < total; i++) out.push(h('span', { key: i, className: cx('sd-mark', i < on && 'is-on') }));
    return out;
  }

  /* ── Icon: straight cuts, sharp corners ───────────── */
  var ICONS = {
    back: 'M14.5 5 7.5 12l7 7',
    forward: 'M9.5 5l7 7-7 7',
    pause: 'M9 6v12M15 6v12',
    play: 'M8.5 6v12l9.5-6z',
    undo: 'M8.5 5.5 4.5 9.5l4 4M4.5 9.5H16V18H9',
    erase: 'M9.5 19.5 4 14l9-9 7 7-7.5 7.5M8.5 9.5l7 7M9.5 19.5H20',
    pencil: 'M4.5 19.5 5.3 15.6 15.6 5.3 18.7 8.4 8.4 18.7zM13.5 7.4l3.1 3.1M5.3 15.6l3.1 3.1',
    hint: 'M10.5 10.5h3v3h-3zM12 3.5v4M12 16.5v4M3.5 12h4M16.5 12h4M6 6l2.8 2.8M15.2 15.2 18 18M18 6l-2.8 2.8M8.8 15.2 6 18',
    share: 'M12 15V4M7.5 8.5 12 4l4.5 4.5M5 12.5V20h14v-7.5',
    close: 'M6 6l12 12M18 6 6 18',
    /* a tear-off page: binding band, two rings, one square for the day */
    calendar: 'M4.5 6.5h15v13h-15zM4.5 10.5h15M8.5 4v4M15.5 4v4M10.5 13.5h3v3h-3z',
    /* three rails with square knobs */
    sliders: 'M4 7h4M12 7h8M8 5h4v4H8zM4 12h10M18 12h2M14 10h4v4h-4zM4 17h4M12 17h8M8 15h4v4H8z',
    /* four corners of a viewfinder around one cell */
    loupe: 'M4 9V4h5M15 4h5v5M20 15v5h-5M9 20H4v-5M10.5 10.5h3v3h-3z',
    /* a speaker cut from straight lines; two bars of sound beside it, or a cross for silence */
    sound: 'M4.5 9.5H8l4.5-4v13L8 14.5H4.5zM16 9.5v5M19 7.5v9',
    mute: 'M4.5 9.5H8l4.5-4v13L8 14.5H4.5zM15.5 9.5l5 5M20.5 9.5l-5 5'
  };
  function Icon(p) {
    var size = p.size || 24;
    return h('svg', {
      className: cx('sd-icon', p.className),
      width: size, height: size, viewBox: '0 0 24 24',
      role: p.label ? 'img' : undefined,
      'aria-label': p.label || undefined,
      'aria-hidden': p.label ? undefined : 'true',
      focusable: 'false'
    }, h('path', { d: ICONS[p.name] || '' }));
  }

  /* ── Cell ─────────────────────────────────────────── */
  function Cell(p) {
    var n = sizeOf(p.size);
    var v = p.value | 0;
    var st = Array.isArray(p.state) ? p.state : (p.state ? [p.state] : []);
    var content = null;
    if (v) {
      content = h('span', {
        className: cx('sd-digit', p.given ? 'digit-given sd-digit--given' : 'digit-entered sd-digit--entered')
      }, symbol(v, n));
    } else {
      var list = noteValues(p.notes);
      if (list.length) {
        var grid = noteGrid(n), marks = [];
        for (var k = 1; k <= n; k++) {
          marks.push(h('span', { key: k, className: 'sd-note' }, list.indexOf(k) >= 0 ? symbol(k, n) : ''));
        }
        content = h('span', {
          className: 'sd-notes digit-note', 'aria-hidden': 'true',
          style: { '--sd-note-cols': grid[0], '--sd-note-rows': grid[1] }
        }, marks);
      }
    }
    return h('button', {
      type: 'button',
      className: cx('sd-cell', p.given && 'is-given', st.map(function (s) { return 'is-' + s; }).join(' '), p.className),
      'aria-label': p.label,
      'aria-current': st.indexOf('selected') >= 0 ? 'true' : undefined,
      tabIndex: p.tabIndex,
      'data-index': p.index,
      onClick: p.onSelect,
      style: p.style
    }, content);
  }

  /* ── Board: every size on one width, 342px = 9 × cell ── */
  function lines(cols, rows, boldCol, boldRow) {
    var thin = [], bold = [];
    for (var x = 1; x < cols; x++) {
      var bx = boldCol(x);
      (bx ? bold : thin).push(h('line', { key: 'v' + x, x1: x, y1: 0, x2: x, y2: rows, className: cx('sd-line', bx && 'sd-line--box') }));
    }
    for (var y = 1; y < rows; y++) {
      var by = boldRow(y);
      (by ? bold : thin).push(h('line', { key: 'h' + y, x1: 0, y1: y, x2: cols, y2: y, className: cx('sd-line', by && 'sd-line--box') }));
    }
    bold.push(h('rect', { key: 'frame', x: 0, y: 0, width: cols, height: rows, className: 'sd-line sd-line--box' }));
    return h('svg', {
      className: 'sd-lines', viewBox: '0 0 ' + cols + ' ' + rows, preserveAspectRatio: 'none',
      'aria-hidden': 'true', focusable: 'false'
    }, thin.concat(bold));
  }

  function Board(p) {
    var React = window.React;
    var ref = React.useRef(null), portRef = React.useRef(null), wasLoupe = React.useRef(false);
    var T = useText();
    var n = sizeOf(p.size), G = geo(n), len = n * n;
    var g = digits(p.givens, n), e = digits(p.entries, n);
    var hidden = !!p.hidden;
    /* the loupe shows the board at the classic cell (38px) in a 9 × 9 window; paused boards stay whole */
    var loupe = !!p.loupe && n > 9 && !hidden;
    var sel = (p.selected === 0 || p.selected) ? p.selected : null;
    var selVal = sel != null ? (g[sel] || e[sel]) : 0;
    var focus = p.focus || 'all';

    function related(i) {
      if (focus === 'none') return false;
      if (focus === 'row') return G.row(i) === G.row(sel);
      if (focus === 'col') return G.col(i) === G.col(sel);
      if (focus === 'box') return G.box(i) === G.box(sel);
      return G.peer(i, sel);
    }

    /* roving focus: when the board already holds focus, follow the selection */
    React.useEffect(function () {
      var root = ref.current;
      if (!root || sel == null || !root.contains(document.activeElement)) return;
      var btn = root.querySelector('[data-index="' + sel + '"]');
      if (btn && btn !== document.activeElement) btn.focus({ preventScroll: true });
    }, [sel]);

    /* the loupe window opens centred on the selection, then keeps one cell of margin around it */
    React.useEffect(function () {
      var port = portRef.current, entering = loupe && !wasLoupe.current;
      wasLoupe.current = loupe;
      if (!port || !loupe) return;
      var s = sel != null ? sel : centre(n);
      var cs = port.scrollWidth / n, view = port.clientWidth;
      function axis(pos, cur) {
        if (entering) return pos - (view - cs) / 2;
        if (pos < cur + cs) return pos - cs;
        if (pos + cs > cur + view - cs) return pos + 2 * cs - view;
        return cur;
      }
      port.scrollLeft = axis((s % n) * cs, port.scrollLeft);
      port.scrollTop = axis(((s / n) | 0) * cs, port.scrollTop);
    }, [sel, loupe, n]);

    var cells = [];
    for (var i = 0; i < len; i++) cells.push(boardCell(i));
    function boardCell(i) {
      var v = g[i] || e[i];
      var notes = v ? [] : noteValues(p.notes && p.notes[i]);
      var st = [];
      if (!hidden && sel != null) {
        if (i === sel) st.push('selected');
        else if (selVal && v === selVal) st.push('same');
        else if (related(i)) st.push('related');
      }
      var label = T.rowCol(G.row(i) + 1, G.col(i) + 1) + ': ' +
        (v ? symbol(v, n) + (g[i] ? ', ' + T.given : '')
           : (notes.length ? T.marks + ' ' + notes.map(function (k) { return symbol(k, n); }).join(' ') : T.empty));
      return h(Cell, {
        key: i, index: i, size: n,
        value: hidden ? 0 : v,
        given: !!g[i],
        notes: hidden ? null : notes,
        state: st,
        label: hidden ? T.hiddenPaused : label,
        tabIndex: i === (sel != null ? sel : 0) ? 0 : -1,
        onSelect: p.onSelect && !hidden ? function () { p.onSelect(i); } : undefined
      });
    }

    var double = p.frame !== 'single';
    var board = h('div', {
      ref: ref,
      className: cx('sd-board', 'sd-board--n' + n, double && !loupe && 'sd-board--double', loupe && 'sd-board--loupe'),
      style: { '--sd-n': n },
      role: 'group',
      'aria-label': p.label || T.boardOf(sizeLabel(n))
    },
      cells,
      lines(n, n, function (x) { return x % G.bc === 0; }, function (y) { return y % G.br === 0; }),
      hidden ? h('div', { className: 'sd-board-veil' },
        h('span', { className: 'sd-veil-title heading-display' }, T.paused)) : null);

    return h('div', { className: cx('sd-board-frame', p.className) }, loupe
      ? h('div', { className: cx('sd-board-window', double && 'sd-board-window--double') },
          h('div', { className: 'sd-board-port', ref: portRef }, board))
      : board);
  }

  /* ── NumberPad: one key per column up to 9; past 9, rows balanced on both axes ── */
  function padRows(n) {
    if (n <= 9) return [n];
    var rows = Math.ceil(n / 9), base = Math.floor(n / rows), extra = n % rows;
    if (rows === 2) return [base + extra, base];
    if (extra === 1) return [base, base + 1, base];
    if (extra === 2) return [base + 1, base, base + 1];
    return [base, base, base];
  }
  function NumberPad(p) {
    var T = useText();
    var n = sizeOf(p.size), done = p.done || [], rows = padRows(n);
    var per = Math.max.apply(null, rows), next = 1;
    var rowEls = rows.map(function (count, r) {
      var keys = [];
      for (var k = 0; k < count; k++) keys.push(padKey(next++));
      return h('div', { key: r, className: 'sd-pad-row' }, keys);
    });
    function padKey(d) {
      var isDone = has(done, d), sym = symbol(d, n);
      return h('button', {
        key: d, type: 'button',
        className: cx('sd-key', isDone && 'is-done', p.active === d && 'is-active'),
        disabled: isDone,
        'aria-label': isDone ? T.allPlaced(sym) : sym,
        'aria-pressed': p.active != null ? p.active === d : undefined,
        onClick: p.onInput ? function () { p.onInput(d); } : undefined
      }, h('span', { className: 'sd-key-digit digit-given' }, sym));
    }
    return h('div', {
      className: cx('sd-pad', 'sd-pad--rows' + rows.length, p.className),
      style: { '--sd-per-row': per },
      role: 'group', 'aria-label': n > 9 ? T.letters : T.digits
    }, rowEls);
  }

  /* ── ToolButton / ToolBar ─────────────────────────── */
  function ToolButton(p) {
    return h('button', {
      type: 'button',
      className: cx('sd-tool', p.active && 'is-on', p.className),
      'aria-pressed': p.toggle ? !!p.active : undefined,
      disabled: p.disabled,
      onClick: p.onClick
    },
      h('span', { className: 'sd-tool-well' }, h(Icon, { name: p.icon })),
      h('span', { className: 'sd-tool-label ui-label' }, p.label));
  }

  function ToolBar(p) {
    var T = useText(), hints = p.hints == null ? 3 : p.hints;
    return h('div', { className: cx('sd-tools', p.className), role: 'toolbar', 'aria-label': T.tools },
      h(ToolButton, { icon: 'undo', label: T.undo, disabled: p.canUndo === false, onClick: p.onUndo }),
      h(ToolButton, { icon: 'erase', label: T.erase, disabled: p.canErase === false, onClick: p.onErase }),
      h(ToolButton, { icon: 'pencil', label: T.notes, toggle: true, active: !!p.notes, onClick: p.onNotes }),
      /* hints: false — a game without hints: three tools, the hint is not there at all */
      hints === false ? null : h(ToolButton, { icon: 'hint', label: T.hintLeft(hints), disabled: hints === 0, onClick: p.onHint }));
  }

  /* ── Seal: a square stamp with the 3×3 grid ───────── */
  function Seal(p) {
    var T = useText(), size = p.size || 24;
    var variant = p.variant === 'outline' ? 'outline' : 'solid';
    var ls = [1, 2].map(function (k) {
      return [
        h('line', { key: 'v' + k, x1: k, y1: 0, x2: k, y2: 3 }),
        h('line', { key: 'h' + k, x1: 0, y1: k, x2: 3, y2: k })
      ];
    });
    return h('span', {
      className: cx('sd-seal', 'sd-seal--' + variant, p.className),
      role: 'img', 'aria-label': p.label || T.app,
      style: { width: size, height: size }
    }, h('svg', { viewBox: '0 0 3 3', preserveAspectRatio: 'none', 'aria-hidden': 'true', focusable: 'false' }, ls));
  }

  /* ── Difficulty / Timer ───────────────────────────── */
  function Difficulty(p) {
    var T = useText();
    return h('span', { className: cx('sd-level ui-body', p.className) }, T.levels[p.level] || T.levels[2]);
  }

  function Timer(p) {
    var T = useText(), s = Math.max(0, p.seconds | 0);
    var text = clock(s);
    return h('time', {
      className: cx('sd-timer numerals', p.paused && 'is-paused', p.className),
      dateTime: 'PT' + Math.floor(s / 60) + 'M' + (s % 60) + 'S',
      'aria-label': T.timeAt(text, p.paused)
    }, text);
  }

  /* ── Button ───────────────────────────────────────── */
  function Button(p) {
    var rest = {};
    for (var k in p) if (k !== 'variant' && k !== 'children' && k !== 'className') rest[k] = p[k];
    rest.type = p.type || 'button';
    rest.className = cx('sd-btn', 'sd-btn--' + (p.variant === 'quiet' ? 'quiet' : 'sumi'), p.className);
    return h('button', rest, h('span', { className: 'sd-btn-label ui-body' }, p.children));
  }

  /* ── shared pieces of the screens ─────────────────── */
  function Stat(p) {
    return h('div', { className: 'sd-stat' },
      h('dt', { className: 'sd-stat-term ui-label' }, p.term),
      h('dd', { className: 'sd-stat-value' }, p.children));
  }
  function num(v) { return h('span', { className: 'sd-num numerals' }, String(v)); }
  function navButton(icon, label, onClick, disabled) {
    return h('button', { type: 'button', className: 'sd-icon-btn', 'aria-label': label, onClick: onClick, disabled: disabled }, h(Icon, { name: icon }));
  }
  function spacer() { return h('span', { 'aria-hidden': 'true' }); }
  /* ── MusicToggle: the music switch. It stands in the centre of every screen's top bar, so the music
     is one press away anywhere. Controlled by `on` and `onToggle`; without onToggle it keeps its own state ── */
  function MusicToggle(p) {
    var T = useText(), own = useState(p.on !== false), controlled = typeof p.onToggle === 'function';
    var on = controlled ? p.on !== false : own[0];
    return h('button', {
      type: 'button', className: cx('sd-icon-btn', p.className),
      'aria-label': p.label || T.music, 'aria-pressed': on,
      onClick: controlled ? p.onToggle : function () { own[1](!on); }
    }, h(Icon, { name: on ? 'sound' : 'mute' }));
  }
  /* every screen takes `music` ('on' | 'off') and `onMusic` for its switch */
  function musicButton(p) { return h(MusicToggle, { on: p.music !== 'off', onToggle: p.onMusic }); }
  function screenHeader(title, onBack, p, T) {
    return h('header', { className: 'sd-header' },
      h('div', { className: 'sd-nav' }, navButton('back', T.back, onBack), musicButton(p || {}), spacer()),
      h('div', { className: 'sd-header-titles' },
        h('h1', { className: 'sd-header-title' }, h('span', { className: 'ui-title' }, title))));
  }
  /* timer: 'up' — elapsed, 'down' — what is left, 'off' — the board size in its place */
  function timeStat(p, T) {
    var mode = p.timer || 'up';
    if (mode === 'off') return h(Stat, { term: T.board }, h('span', { className: 'sd-level ui-body' }, sizeLabel(p.size)));
    return h(Stat, { term: mode === 'down' ? T.timeLeft : T.time }, h(Timer, { seconds: p.seconds, paused: p.paused }));
  }

  /* ── GameHeader: everything on the centre axis ──────
     the music switch in the centre of the nav; from 12 × 12 the loupe stands beside it, the pair on the axis */
  function GameHeader(p) {
    var T = useText();
    var center = sizeOf(p.size) >= 12
      ? h('div', { className: 'sd-nav-pair' },
          h('button', {
            type: 'button', className: cx('sd-icon-btn', p.loupe && 'is-on'),
            'aria-label': T.loupe, 'aria-pressed': !!p.loupe, disabled: !!p.paused, onClick: p.onLoupe
          }, h(Icon, { name: 'loupe' })),
          musicButton(p))
      : musicButton(p);
    return h('header', { className: cx('sd-header', p.className) },
      h('div', { className: 'sd-nav' },
        navButton('back', T.back, p.onBack),
        center,
        navButton(p.paused ? 'play' : 'pause', p.paused ? T.resume : T.pause, p.onPause)),
      h('div', { className: 'sd-header-titles' },
        h('h1', { className: 'sd-header-title' }, h('span', { className: 'ui-title' }, p.title || T.daily)),
        p.date ? h('p', { className: 'sd-header-date ui-label' }, p.date) : null),
      /* two figures, one on each side of the axis */
      h('dl', { className: 'sd-stats' },
        h(Stat, { term: T.level }, h(Difficulty, { level: p.level })),
        timeStat(p, T)));
  }

  /* ── GameScreen ───────────────────────────────────── */
  function GameScreen(p) {
    var T = useText(), n = sizeOf(p.size);
    var g = digits(p.givens, n), e = digits(p.entries, n);
    var done = p.done || doneDigits(g, e, n);
    var sel = (p.selected === 0 || p.selected) ? p.selected : null;

    function onKeyDown(ev) {
      if (ev.metaKey || ev.ctrlKey || ev.altKey) {
        if ((ev.key === 'z' || ev.key === 'Z' || ev.key === 'я') && p.onUndo) { p.onUndo(); ev.preventDefault(); }
        return;
      }
      var k = ev.key, val = 0;
      if (n <= 9 && /^[1-9]$/.test(k)) val = +k;
      else if (n > 9 && /^[a-zA-Z]$/.test(k)) val = k.toUpperCase().charCodeAt(0) - 64;
      if (val && val <= n && p.onInput) { p.onInput(val); ev.preventDefault(); return; }
      if ((k === 'Backspace' || k === 'Delete' || (n <= 9 && k === '0')) && p.onErase) { p.onErase(); ev.preventDefault(); return; }
      if ((k === ' ' || k === 'т' || k === 'Т' || (n <= 9 && (k === 'n' || k === 'N'))) && p.onNotes) { p.onNotes(); ev.preventDefault(); return; }
      var dir = { ArrowUp: [-1, 0], ArrowDown: [1, 0], ArrowLeft: [0, -1], ArrowRight: [0, 1] }[k];
      if (dir && p.onSelect) {
        var s = sel == null ? centre(n) : sel;
        var r = ((s / n | 0) + dir[0] + n) % n, c = (s % n + dir[1] + n) % n;
        p.onSelect(r * n + c);
        ev.preventDefault();
      }
    }

    return h('section', { className: cx('sd-screen', n > 9 && 'sd-screen--large', p.className), lang: T.lang, 'aria-label': T.app, onKeyDown: onKeyDown },
      h(GameHeader, {
        title: p.title, level: p.level, date: p.date, size: n,
        seconds: p.seconds, paused: p.paused, timer: p.timer,
        loupe: p.loupe, onLoupe: p.onLoupe, music: p.music, onMusic: p.onMusic,
        onBack: p.onBack, onPause: p.onPause
      }),
      h('div', { className: 'sd-screen-board' },
        h(Board, {
          size: n, givens: g, entries: e, notes: p.notes,
          selected: sel, hidden: p.paused, loupe: p.loupe, onSelect: p.onSelect
        })),
      h('div', { className: 'sd-screen-gap' }),
      h('div', { className: 'sd-screen-controls' },
        h(ToolBar, {
          notes: p.notesMode, hints: p.hints, canUndo: p.canUndo,
          onUndo: p.onUndo, onErase: p.onErase, onNotes: p.onNotes, onHint: p.onHint
        }),
        h(NumberPad, { size: n, done: done, onInput: p.onInput })));
  }

  /* ── SolvedScreen ─────────────────────────────────── */
  function SolvedScreen(p) {
    var T = useText(), n = sizeOf(p.size);
    var sol = digits(p.solution, n), g = digits(p.givens, n);
    var entries = sol.map(function (v, i) { return g[i] ? 0 : v; });
    return h('section', { className: cx('sd-screen sd-screen--solved', p.className), lang: T.lang, 'aria-label': T.puzzleSolved },
      h('div', { className: 'sd-nav' },
        navButton('back', T.back, p.onBack),
        musicButton(p),
        navButton('share', T.share, p.onShare)),
      h('div', { className: 'sd-solved-head' },
        h(Seal, { size: 40, label: T.solved }),
        h('h1', { className: 'sd-solved-title' }, h('span', { className: 'heading-display' }, p.title || T.solved)),
        h('p', { className: 'sd-header-date ui-label' }, [p.caption || T.daily, p.date].filter(Boolean).join(' · '))),
      h('div', { className: 'sd-screen-board sd-screen-board--solved' },
        h(Board, { size: n, givens: g, entries: entries, label: T.solvedBoard })),
      h('dl', { className: 'sd-stats sd-stats--solved' },
        p.timer === 'off'
          ? h(Stat, { term: T.board }, h('span', { className: 'sd-level ui-body' }, sizeLabel(n)))
          : h(Stat, { term: T.time }, h(Timer, { seconds: p.seconds })),
        h(Stat, { term: T.hints }, num(p.hintsUsed === false ? '—' : p.hintsUsed | 0))),
      h('div', { className: 'sd-screen-gap' }),
      h('div', { className: 'sd-screen-controls' },
        /* «Новая игра» opens the choice of the next one: board, level, time and hints */
        h(Button, { onClick: p.onNew }, p.nextLabel || T.newGame)));
  }

  /* ── OverScreen: the time ran out (the countdown) ─── */
  function OverScreen(p) {
    var T = useText();
    return h('section', { className: cx('sd-screen sd-screen--over', p.className), lang: T.lang, 'aria-label': T.gameOver },
      h('div', { className: 'sd-nav' }, navButton('back', T.back, p.onBack), musicButton(p), spacer()),
      h('div', { className: 'sd-screen-gap' }),
      h('div', { className: 'sd-solved-head' },
        h(Seal, { size: 40, variant: 'outline', label: T.notSolved }),
        h('h1', { className: 'sd-solved-title sd-over-title' },
          h('span', { className: 'heading-display' }, p.title || T.timeUp)),
        h('p', { className: 'sd-header-date ui-label' }, [p.caption || T.daily, p.date].filter(Boolean).join(' · '))),
      h('dl', { className: 'sd-stats sd-stats--solved' },
        h(Stat, { term: T.limit }, h(Timer, { seconds: p.seconds })),
        h(Stat, { term: T.filled }, num((p.filled | 0) + '/' + (p.total | 0)))),
      h('div', { className: 'sd-screen-gap' }),
      h('div', { className: 'sd-screen-controls sd-screen-controls--pair' },
        h(Button, { onClick: p.onRetry }, p.retryLabel || T.startOver),
        h(Button, { variant: 'quiet', onClick: p.onHome }, T.toHome)));
  }

  /* ── SplashScreen: the seal inks itself in while the app loads ──
     centre first, then the four corners, then the four sides: every frame stays symmetric */
  var SPLASH_STEPS = [1, 2, 1, 2, 0, 2, 1, 2, 1];
  function SplashScreen(p) {
    var T = useText(), still = p.animate === false;
    var cells = SPLASH_STEPS.map(function (step, i) {
      return h('span', { key: i, className: 'sd-splash-cell', style: { '--sd-delay': step * 240 + 'ms' } });
    });
    return h('section', {
      className: cx('sd-splash', still ? 'sd-splash--still' : 'sd-splash--animate', p.className),
      role: 'status', 'aria-busy': still ? undefined : 'true', lang: T.lang, 'aria-label': p.label || T.loading,
      onClick: p.onClick
    },
      h('div', { className: 'sd-splash-center' },
        h('div', { className: 'sd-splash-mark', 'aria-hidden': 'true' }, cells),
        h('div', { className: 'sd-splash-words' },
          h('h1', { className: 'sd-splash-title heading-display' }, p.title || T.app),
          p.tagline === '' ? null : h('p', { className: 'sd-splash-tag ui-body' }, p.tagline || T.tagline))));
  }

  /* ── DayCard: the daily puzzle as a tear-off calendar page ── */
  function DayCard(p) {
    var T = useText();
    return h('div', { className: cx('sd-day', p.className), role: 'group', 'aria-label': p.label || T.daily },
      h('time', { className: 'sd-day-date', dateTime: p.dateTime },
        h('span', { className: 'sd-day-month ui-label' }, p.month),
        h('span', { className: 'sd-day-num day-display' }, String(p.day)),
        h('span', { className: 'sd-day-week ui-label' }, p.weekday)),
      p.season ? h('p', { className: 'sd-day-season ui-body' }, p.season) : null);
  }

  /* ── LevelPicker: four equal columns, depth told by filled squares ── */
  function LevelPicker(p) {
    var T = useText();
    var items = [1, 2, 3, 4].map(function (lv) {
      return h('button', {
        key: lv, type: 'button',
        className: cx('sd-pick', p.value === lv && 'is-on'),
        'aria-pressed': p.value != null ? p.value === lv : undefined,
        onClick: p.onSelect ? function () { p.onSelect(lv); } : undefined
      },
        h('span', { className: 'sd-pick-marks', 'aria-hidden': 'true' }, markRow(lv, 4)),
        h('span', { className: 'sd-pick-label ui-body' }, T.levels[lv]));
    });
    return h('div', { className: cx('sd-picker', p.className), role: 'group', 'aria-label': p.label || T.level }, items);
  }

  /* ── HomeScreen: today's page, one action, then the rest ── */
  function HomeScreen(p) {
    var T = useText(), state = p.state || 'new';
    var play = state === 'progress' ? T.carryOn + ' · ' + clock(p.seconds)
      : state === 'solved' ? T.solved + ' · ' + clock(p.seconds)
      : state === 'over' ? T.startOver
      : T.start;
    return h('section', { className: cx('sd-screen sd-screen--home', p.className), lang: T.lang, 'aria-label': T.app },
      h('header', { className: 'sd-header' },
        h('div', { className: 'sd-nav' },
          navButton('calendar', T.archive, p.onArchive),
          musicButton(p),
          navButton('sliders', T.settings, p.onSettings)),
        h('div', { className: 'sd-header-titles' },
          h('h1', { className: 'sd-header-title' }, h('span', { className: 'ui-title' }, p.title || T.app)))),
      /* the statistics and the tutorial as tabs under the title, above the daily puzzle; each opens its screen */
      h('nav', { className: 'sd-home-tabs', 'aria-label': T.sections },
        h('button', { type: 'button', className: 'sd-link ui-label', onClick: p.onStats }, T.stats),
        h('button', { type: 'button', className: 'sd-link ui-label', onClick: p.onTutorial }, T.tutorial)),
      h('div', { className: 'sd-screen-gap' }),
      h('div', { className: 'sd-home-daily' },
        h('h2', { className: 'sd-section-label ui-label' }, T.daily + ' · ' + (T.levels[p.level] || T.levels[2])),
        h(DayCard, { day: p.day, month: p.month, weekday: p.weekday, season: p.season, dateTime: p.dateTime, label: p.dateLabel }),
        h(Button, { variant: state === 'solved' ? 'quiet' : 'sumi', onClick: p.onPlay }, play)),
      h('div', { className: 'sd-screen-gap' }),
      h('div', { className: 'sd-home-foot' },
        h('div', { className: 'sd-home-new' },
          /* a level opens the new game with it; the board, the time and the hints are chosen there */
          h('h2', { className: 'sd-section-label ui-label' }, T.newGame),
          h(LevelPicker, { onSelect: p.onNew })),
        h('dl', { className: 'sd-stats sd-stats--home' },
          h(Stat, { term: T.streak }, num(p.streak | 0)),
          h(Stat, { term: T.solved }, num(p.solved | 0)),
          h(Stat, { term: T.best }, num(p.best != null ? clock(p.best) : '—')))));
  }

  /* ── NewGameScreen: every new game starts here — the board, the level, the time and the hints.
     It opens on the last game's choice; the limit shows only for the countdown ── */
  function NewGameScreen(p) {
    var T = useText(), size = sizeOf(p.size), level = isLevel(p.level) ? p.level : 2;
    var timer = p.timer === 'down' || p.timer === 'off' ? p.timer : 'up', limit = p.limit || 20;
    var hints = p.hints === 'off' ? 'off' : 'on';
    function change(key) { return function (v) { if (p.onChange) p.onChange(key, v); }; }
    return h('section', { className: cx('sd-screen sd-screen--newgame', p.className), lang: T.lang, 'aria-label': T.newGame },
      screenHeader(p.title || T.newGame, p.onBack, p, T),
      h('div', { className: 'sd-settings' },
        setting(T.board, h(Segmented, {
          label: T.board, columns: 4, value: size, onChange: change('size'),
          options: SIZES.map(function (n) { return { value: n, label: sizeLabel(n) }; })
        })),
        setting(T.level, h(LevelPicker, { value: level, onSelect: change('level') })),
        setting(T.time, h(Segmented, {
          label: T.time, value: timer, onChange: change('timer'),
          options: [{ value: 'up', label: T.stopwatch }, { value: 'down', label: T.countdown }, { value: 'off', label: T.noTimer }]
        })),
        timer === 'down' ? setting(T.limit, h(Segmented, {
          label: T.limit, value: limit, onChange: change('limit'),
          options: [10, 20, 30, 60].map(function (m) { return { value: m, label: T.minutes(m) }; })
        })) : null,
        setting(T.hints, h(Segmented, {
          label: T.hints, value: hints, onChange: change('hints'),
          options: [{ value: 'on', label: T.withHints }, { value: 'off', label: T.noHints }]
        }))),
      h('div', { className: 'sd-screen-gap' }),
      h('div', { className: 'sd-screen-controls' },
        h(Button, { onClick: p.onStart ? function () { p.onStart({ size: size, level: level, timer: timer, limit: limit, hints: hints }); } : undefined },
          T.start + ' · ' + sizeLabel(size) + ' · ' + T.levels[level])));
  }

  /* ── Segmented: equal cells on the 9-cell width, hairlines between; the chosen one inverts.
     columns wraps the options into a grid (16 board sizes → 4 × 4) ── */
  function Segmented(p) {
    var opts = p.options || [], cols = p.columns | 0;
    return h('div', {
      className: cx('sd-seg', cols && 'sd-seg--grid', p.className), role: 'group', 'aria-label': p.label,
      style: cols ? { '--sd-cols': cols } : undefined
    },
      opts.map(function (o) {
        var on = o.value === p.value;
        return h('button', {
          key: String(o.value), type: 'button',
          className: cx('sd-seg-opt', on && 'is-on', o.glyph && 'has-glyph'),
          lang: o.lang,
          'aria-pressed': on,
          'aria-label': o.ariaLabel,
          onClick: p.onChange ? function () { p.onChange(o.value); } : undefined
        },
          o.glyph ? h('span', { className: 'sd-seg-glyph', 'aria-hidden': 'true' }, o.glyph) : null,
          h('span', { className: 'sd-seg-label ui-body' }, o.label));
      }));
  }
  /* a theme's swatch is drawn in that theme's own paper and ink */
  function themeGlyph(theme) {
    if (theme === 'system') {
      return h('span', { className: 'sd-swatch-pair' },
        h('span', { className: 'sd-swatch', 'data-theme': 'light' }),
        h('span', { className: 'sd-swatch', 'data-theme': 'dark' }));
    }
    return h('span', { className: 'sd-swatch', 'data-theme': theme });
  }

  /* ── one choice on the axis: its label, the control, a note under it; the new game and the settings are columns of these ── */
  function setting(label, control, note) {
    return h('div', { className: 'sd-set', key: label },
      h('h2', { className: 'sd-section-label ui-label' }, label),
      control,
      note ? h('p', { className: 'sd-set-note ui-label' }, note) : null);
  }
  function SettingsScreen(p) {
    function change(key) { return function (v) { if (p.onChange) p.onChange(key, v); }; }
    var T = useText();
    return h('section', { className: cx('sd-screen sd-screen--settings', p.className), lang: T.lang, 'aria-label': T.settings },
      screenHeader(T.settings, p.onBack, p, T),
      /* only the app's own choices — theme, music, language; the board, the time and the hints belong to each new game */
      h('div', { className: 'sd-settings' },
        setting(T.theme, h(Segmented, {
          label: T.theme, value: p.theme || 'system', onChange: change('theme'),
          options: [
            { value: 'light', label: T.paper, glyph: themeGlyph('light') },
            { value: 'dark', label: T.lacquer, glyph: themeGlyph('dark') },
            { value: 'system', label: T.auto, glyph: themeGlyph('system') }
          ]
        })),
        /* the music as a row too: the same setting as the switch in the top bar */
        setting(T.music, h(Segmented, {
          label: T.music, value: p.music === 'off' ? 'off' : 'on', onChange: change('music'),
          options: [{ value: 'on', label: T.musicTitle }, { value: 'off', label: T.silence }]
        })),
        /* the language changes at once, like the theme; each one is named in itself */
        setting(T.language, h(Segmented, {
          label: T.language, value: TEXT[p.lang] ? p.lang : T.lang, onChange: change('lang'),
          options: Object.keys(TEXT).map(function (k) { return { value: k, label: TEXT[k].langName, lang: k }; })
        }))),
      h('div', { className: 'sd-screen-gap' }),
      p.note ? h('div', { className: 'sd-screen-controls' }, h('p', { className: 'sd-section-label ui-label' }, p.note)) : null);
  }

  /* ── TimeChart: one bar per day, square ends on the baseline ── */
  function dayText(d, T) {
    if (!d) return '';
    if (d.state === 'progress') return d.label + ' · ' + T.inProgress + ', ' + clock(d.seconds);
    if (d.state === 'missed' || d.seconds == null) return d.label + ' · ' + T.missed;
    return d.label + ' · ' + clock(d.seconds);
  }
  function TimeChart(p) {
    var T = useText(), st = useState(-1), hover = st[0], setHover = st[1];
    var days = p.days || [], count = Math.max(1, days.length);
    var W = 342, H = p.height || 120, TOP = 8;
    var max = 60, sum = 0, solved = 0;
    days.forEach(function (d) {
      if (d.seconds != null && d.state !== 'missed') max = Math.max(max, d.seconds);
      if (d.state === 'solved' && d.seconds != null) { sum += d.seconds; solved++; }
    });
    var avg = solved ? sum / solved : 0;
    var pitch = W / count, bw = Math.max(4, Math.min(12, pitch - 6));
    function y(s) { return H - (s / max) * (H - TOP); }
    var cols = days.map(function (d, i) {
      var x = i * pitch + (pitch - bw) / 2, mark;
      if (d.state === 'missed' || d.seconds == null) {
        mark = h('rect', { className: 'sd-chart-miss', x: x, y: H - 3, width: bw, height: 1.5 });
      } else if (d.state === 'progress') {
        /* a game just begun still shows a sliver: the open bar never gets a negative height */
        var top = Math.min(y(d.seconds), H - 2);
        mark = h('rect', { className: 'sd-chart-bar sd-chart-bar--open', x: x + 0.5, y: top + 0.5, width: bw - 1, height: H - top - 1 });
      } else {
        mark = h('rect', { className: 'sd-chart-bar', x: x, y: y(d.seconds), width: bw, height: H - y(d.seconds) });
      }
      return h('g', {
        key: i, className: cx('sd-chart-col', hover === i && 'is-hover'),
        onMouseEnter: function () { setHover(i); }, onMouseLeave: function () { setHover(-1); }
      },
        h('rect', {
          className: 'sd-chart-hit', x: i * pitch, y: 0, width: pitch, height: H, tabIndex: 0,
          'aria-label': dayText(d, T),
          onFocus: function () { setHover(i); }, onBlur: function () { setHover(-1); }
        }),
        mark);
    });
    return h('figure', { className: cx('sd-chart', p.className) },
      h('figcaption', { className: cx('sd-chart-cap ui-label', hover >= 0 && 'is-live'), 'aria-live': 'polite' },
        hover >= 0 ? dayText(days[hover], T) : (p.caption || '')),
      h('svg', { className: 'sd-chart-svg', width: W, height: H, viewBox: '0 0 ' + W + ' ' + H, focusable: 'false' },
        cols,
        h('line', { className: 'sd-chart-base', x1: 0, y1: H - 0.5, x2: W, y2: H - 0.5 }),
        avg ? h('line', { className: 'sd-chart-avg', x1: 0, y1: y(avg), x2: W, y2: y(avg) }) : null),
      h('div', { className: 'sd-chart-axis ui-label', 'aria-hidden': 'true' },
        h('span', null, days.length ? days[0].label : ''),
        h('span', null, avg ? T.averageLine(clock(avg)) : ''),
        h('span', null, days.length ? days[days.length - 1].label : '')),
      h('table', { className: 'sd-sr' },
        h('caption', null, p.caption || T.timeByDay),
        h('tbody', null, days.map(function (d, i) {
          return h('tr', { key: i }, h('th', { scope: 'row' }, d.label), h('td', null, dayText(d, T).split(' · ')[1]));
        }))));
  }

  /* ── StatsScreen: the record, the last two weeks, the four levels ── */
  function StatsScreen(p) {
    var T = useText(), levels = p.levels || [];
    function levelOf(lv) {
      for (var i = 0; i < levels.length; i++) if (levels[i].level === lv) return levels[i];
      return {};
    }
    return h('section', { className: cx('sd-screen sd-screen--stats', p.className), lang: T.lang, 'aria-label': T.stats },
      screenHeader(T.stats, p.onBack, p, T),
      h('div', { className: 'sd-screen-gap' }),
      h('div', { className: 'sd-stats-block' },
        h('dl', { className: 'sd-stats sd-stats--flat' },
          h(Stat, { term: T.solved }, num(p.solved | 0)),
          h(Stat, { term: T.streak }, num(p.streak | 0)),
          h(Stat, { term: T.bestStreak }, num(p.bestStreak | 0))),
        h('dl', { className: 'sd-stats sd-stats--flat' },
          h(Stat, { term: T.best }, num(p.best != null ? clock(p.best) : '—')),
          h(Stat, { term: T.average }, num(p.average != null ? clock(p.average) : '—')),
          h(Stat, { term: T.noHints }, num((p.noHints | 0) + '%')))),
      h('div', { className: 'sd-screen-gap' }),
      h(TimeChart, { days: p.days, caption: p.chartCaption || T.chartCaption }),
      h('div', { className: 'sd-screen-gap' }),
      h('div', { className: 'sd-levels' }, [1, 2, 3, 4].map(function (lv) {
        var l = levelOf(lv);
        return h('div', {
          key: lv, className: 'sd-level-col', role: 'group',
          'aria-label': T.levelStat(T.levels[lv], l.solved | 0, l.best != null ? clock(l.best) : '')
        },
          h('span', { className: 'sd-pick-marks', 'aria-hidden': 'true' }, markRow(lv, 4)),
          h('span', { className: 'sd-level-name ui-body' }, T.levels[lv]),
          num(l.solved | 0),
          h('span', { className: 'sd-level-best ui-label' }, l.best != null ? clock(l.best) : '—'));
      })),
      h('div', { className: 'sd-screen-foot' }));
  }

  /* ── MonthGrid: the month on the board's lines ───── */
  function MonthGrid(p) {
    var T = useText(), y = p.year, m = p.month, info = p.days || {};
    var total = new Date(y, m + 1, 0).getDate(), lead = weekdayIndex(y, m, 1);
    var rows = Math.ceil((lead + total) / 7), cells = [];
    for (var k = 0; k < rows * 7; k++) {
      var d = k - lead + 1;
      cells.push(d < 1 || d > total ? h('span', { key: k, className: 'sd-day-cell is-blank', 'aria-hidden': 'true' }) : dayCell(d));
    }
    function dayCell(d) {
      var state = (info[d] && info[d].state) || 'none';
      var isSel = p.selected === d;
      return h('button', {
        key: 'd' + d, type: 'button',
        className: cx('sd-day-cell', 'is-' + state, p.today === d && 'is-today', isSel && 'is-selected'),
        disabled: state === 'future',
        'aria-pressed': isSel,
        'aria-label': T.dayMonth(d, m) + (T.dayStates[state] ? ', ' + T.dayStates[state] : '') + (p.today === d ? ', ' + T.today : ''),
        onClick: p.onSelect ? function () { p.onSelect(d); } : undefined
      }, h('span', { className: 'sd-day-cell-num ui-body' }, String(d)));
    }
    return h('div', { className: cx('sd-month', p.className) },
      h('div', { className: 'sd-month-week', 'aria-hidden': 'true' },
        T.weekShort.map(function (w) { return h('span', { key: w, className: 'ui-label' }, w); })),
      h('div', { className: 'sd-month-grid', role: 'group', 'aria-label': T.months[m] + ' ' + y, style: { '--sd-rows': rows } },
        cells,
        lines(7, rows, function () { return false; }, function () { return false; })),
      h('div', { className: 'sd-month-legend ui-label', 'aria-hidden': 'true' },
        h('span', null, h('i', { className: 'sd-key-solved' }), T.solved),
        h('span', null, h('i', { className: 'sd-key-progress' }), T.started),
        h('span', null, h('i', { className: 'sd-key-today' }), T.todayLabel)));
  }

  /* ── CalendarScreen: the archive of daily puzzles ── */
  function CalendarScreen(p) {
    var T = useText(), y = p.year, m = p.month, sel = p.selected;
    var info = (sel && p.days && p.days[sel]) || {};
    var state = info.state || 'none';
    var status = {
      solved: T.solved + ' · ' + clock(info.seconds),
      progress: T.started + ' · ' + clock(info.seconds),
      missed: T.notSolvedDay,
      future: T.opens(sel, m)
    }[state] || '';
    var action = { solved: [T.view, 'quiet'], progress: [T.carryOn, 'sumi'], missed: [T.solve, 'sumi'] }[state];
    return h('section', { className: cx('sd-screen sd-screen--calendar', p.className), lang: T.lang, 'aria-label': T.archive },
      screenHeader(T.archive, p.onBack, p, T),
      h('div', { className: 'sd-screen-gap' }),
      h('div', { className: 'sd-cal' },
        h('div', { className: 'sd-cal-head' },
          navButton('back', T.prevMonth, p.onPrev, p.canPrev === false),
          h('h2', { className: 'sd-cal-title ui-title' }, T.months[m] + ' ' + y),
          navButton('forward', T.nextMonth, p.onNext, p.canNext === false)),
        h(MonthGrid, { year: y, month: m, days: p.days, today: p.today, selected: sel, onSelect: p.onSelect })),
      h('div', { className: 'sd-screen-gap' }),
      sel ? h('div', { className: 'sd-cal-day' },
        h('p', { className: 'sd-cal-date ui-title' }, T.weekdays[weekdayIndex(y, m, sel)] + ', ' + T.dayMonth(sel, m)),
        p.season ? h('p', { className: 'sd-cal-season ui-body' }, p.season) : null,
        h('p', { className: 'sd-cal-status ui-label' }, status),
        action
          ? h(Button, { variant: action[1], onClick: p.onPlay }, action[0])
          : h(Button, { disabled: true }, T.solve)) : null);
  }

  /* ── TutorialScreen: four lessons on a 4×4 board ── */
  var LESSON_SOLUTION = '1234341221434321';
  /* the boards of the four lessons; their titles and texts are in TEXT.<lang>.lessons */
  var LESSONS = [
    { givens: '1230000000000000', target: 3, answer: 4, focus: 'row' },
    { givens: '0200040001000000', target: 13, answer: 3, focus: 'col' },
    { givens: '0000000000430020', target: 15, answer: 1, focus: 'box' },
    { givens: '1000040200000000', target: 4, answer: 3, focus: 'all' }
  ];
  function lessonsIn(T) { return LESSONS.map(function (l, i) { return merge(l, T.lessons[i]); }); }
  function clash(givens, target, d) {
    var G = geo(4), g = digits(givens, 4), found = '';
    ['row', 'col', 'box'].forEach(function (kind) {
      if (found) return;
      for (var j = 0; j < 16; j++) {
        if (j !== target && g[j] === d && G[kind](j) === G[kind](target)) { found = kind; return; }
      }
    });
    return found;
  }
  function TutorialScreen(p) {
    var T = useText(), lessons = p.lessons || lessonsIn(T);
    var s1 = useState(p.step | 0), step = s1[0], setStep = s1[1];
    var s2 = useState(0), entry = s2[0], setEntry = s2[1];
    var total = lessons.length, last = step >= total;

    var nav = h('div', { className: 'sd-nav' }, navButton('close', T.closeTutorial, p.onClose), musicButton(p), spacer());
    var steps = h('span', { className: 'sd-steps', role: 'img', 'aria-label': last ? T.tutorialDone : T.stepOf(step + 1, total) },
      markRow(last ? total : step + 1, total));

    if (last) {
      return h('section', { className: cx('sd-screen sd-screen--tutorial', p.className), lang: T.lang, 'aria-label': T.tutorial },
        nav,
        h('div', { className: 'sd-tut-head' },
          steps,
          h('h1', { className: 'sd-tut-title' }, h('span', { className: 'ui-title' }, T.done)),
          h('p', { className: 'sd-tut-text ui-body' }, T.rule)),
        h('div', { className: 'sd-screen-board' }, h(Board, { size: 4, givens: LESSON_SOLUTION, label: T.solvedLesson })),
        h('div', { className: 'sd-screen-gap' }),
        h('div', { className: 'sd-screen-controls sd-screen-controls--pair' },
          h(Button, { onClick: function () { if (p.onFinish) p.onFinish('play'); } }, T.playSmall),
          h(Button, { variant: 'quiet', onClick: function () { if (p.onFinish) p.onFinish('home'); } }, T.toHome)));
    }

    var L = lessons[step], ok = entry === L.answer, wrong = !!entry && !ok;
    var where = wrong ? clash(L.givens, L.target, entry) : '';
    var msg = ok ? T.correct : wrong ? (where ? T.already(entry, T.where[where]) : T.noFit) : '';
    var entries = [];
    for (var i = 0; i < 16; i++) entries.push(i === L.target ? entry : 0);

    return h('section', { className: cx('sd-screen sd-screen--tutorial', p.className), lang: T.lang, 'aria-label': T.tutorial },
      nav,
      h('div', { className: 'sd-tut-head' },
        steps,
        h('h1', { className: 'sd-tut-title' }, h('span', { className: 'ui-title' }, L.title)),
        h('p', { className: 'sd-tut-text ui-body' }, L.text)),
      h('div', { className: 'sd-screen-board' },
        /* a wrong digit stands like any other: the selection lights the same digit where it already is */
        h(Board, {
          size: 4, givens: L.givens, entries: entries,
          selected: L.target, focus: L.focus, label: T.lessonBoard
        })),
      h('p', { className: cx('sd-tut-msg ui-label', ok && 'is-ok'), 'aria-live': 'polite' }, msg),
      h('div', { className: 'sd-screen-gap' }),
      h('div', { className: 'sd-screen-controls' },
        h(NumberPad, { size: 4, active: entry || null, onInput: function (d) { if (!ok) setEntry(d); } }),
        h(Button, { disabled: !ok, onClick: function () { setStep(step + 1); setEntry(0); } }, step + 1 < total ? T.next : T.done)));
  }

  /* ── Music: «Тихий сад», one endless piece synthesised in the browser ──
     Nothing in it strikes, plucks or keeps a beat: every tone swells in over three seconds and
     fades out over six, brightening as it grows. A drone on open fifths drifts ре → соль → ми → ля,
     close to a minute on each chord, crossfading over sixteen seconds. Above it five voices repeat,
     each on its own period (19 to 41 seconds, no two in step), so the tones meet in a new order every
     time and never line up into a pulse; each voice moves to the chord's tone nearest its last one.
     Yo pentatonic on ре (ре ми соль ля си), three octaves. No files and no network: oscillators and a
     generated room. One seed, so the piece opens the same way each time. */
  var MUSIC_TITLE = TEXT.ru.musicTitle;
  var SECTION = 56, FADE = 16, ATTACK = 3.2, RELEASE = 6.5, TONE = 0.03;
  /* steps 0–14: ре ми соль ля си of the 3rd, 4th and 5th octaves */
  var STEPS = [146.83, 164.81, 196, 220, 246.94, 293.66, 329.63, 392, 440, 493.88, 587.33, 659.26, 783.99, 880, 987.77];
  /* the drone's root (2nd octave) and the degrees (0 ре … 4 си) the voices lean on over it */
  var ROOTS = [
    { degree: 0, hz: 73.42, tones: [0, 1, 3] },   /* ре: ре ми ля */
    { degree: 2, hz: 98, tones: [0, 2, 4] },      /* соль: ре соль си */
    { degree: 1, hz: 82.41, tones: [1, 2, 4] },   /* ми: ми соль си */
    { degree: 3, hz: 110, tones: [1, 3, 4] }      /* ля: ми ля си */
  ];
  /* five voices: lowest and highest step, period and first entry in seconds, pan, level */
  var VOICES = [
    { lo: 3, hi: 7, period: 31.7, at: 9, pan: 0, level: 1 },
    { lo: 5, hi: 9, period: 23.3, at: 1.5, pan: -0.35, level: 0.9 },
    { lo: 7, hi: 11, period: 19.1, at: 5, pan: 0.3, level: 0.75 },
    { lo: 9, hi: 13, period: 29.3, at: 14, pan: -0.15, level: 0.6 },
    { lo: 10, hi: 14, period: 41.3, at: 21, pan: 0.45, level: 0.45 }
  ];
  /* drone voices: ratio to the root, wave, level; the upper octave a hair flat, so it drifts slowly */
  var DRONE = [[1, 'sine', 0.6], [1.5, 'sine', 0.5], [2, 'triangle', 0.4], [1.9988, 'sine', 0.25]];

  function seeded(seed) {
    return function () {
      seed = (seed + 0x6D2B79F5) | 0;
      var t = Math.imul(seed ^ (seed >>> 15), 1 | seed);
      t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
      return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
    };
  }
  function clamp(v, lo, hi) { return v < lo ? lo : v > hi ? hi : v; }
  /* a rise or a fall sampled once: sin² has no corner at either end (tones),
     sin keeps the power even while two chords cross (drone) */
  function curve(up, power) {
    var c = new Float32Array(65);
    for (var i = 0; i <= 64; i++) c[i] = Math.pow(Math.sin((up ? i : 64 - i) / 64 * Math.PI / 2), power);
    return c;
  }
  var RISE = curve(true, 2), FALL = curve(false, 2), CROSS_IN = curve(true, 1), CROSS_OUT = curve(false, 1);
  function scaled(c, k) { var out = new Float32Array(c.length); for (var i = 0; i < c.length; i++) out[i] = c[i] * k; return out; }

  /* per audio context: the room and the tones' wave (a sine with a breath of overtones) */
  function musicKit(ctx) {
    var sr = ctx.sampleRate, R = seeded(7), i, ch;
    var len = Math.floor(sr * 5.5), pre = Math.floor(sr * 0.03), soft = Math.floor(sr * 0.08), room = ctx.createBuffer(2, len, sr);
    for (ch = 0; ch < 2; ch++) {
      var d = room.getChannelData(ch), lp = 0;
      for (i = pre; i < len; i++) {
        lp += (0.7 - 0.6 * i / len) * (R() * 2 - 1 - lp);   /* dark, and darker as it fades */
        /* enters over 80 ms, so the room has no edge either; -60 dB at 5.5 s */
        d[i] = lp * Math.exp(-6.9 * (i - pre) / (len - pre)) * Math.min(1, (i - pre) / soft);
      }
    }
    return {
      ctx: ctx, room: room,
      wave: ctx.createPeriodicWave(new Float32Array([0, 0, 0, 0, 0]), new Float32Array([0, 1, 0.1, 0.04, 0.015]))
    };
  }
  /* the listener's level, a fixed drive, then a slow compressor that only evens the swells out
     (measured below, at the default 0.7) */
  function musicChain(ctx, level) {
    var master = ctx.createGain(), drive = ctx.createGain(), comp = ctx.createDynamicsCompressor();
    master.gain.value = level; drive.gain.value = 2;
    comp.threshold.value = -22; comp.knee.value = 12; comp.ratio.value = 2.5;
    comp.attack.value = 0.05; comp.release.value = 1.2;
    master.connect(drive); drive.connect(comp); comp.connect(ctx.destination);
    return master;
  }
  function musicBus(s, send) {
    var ctx = s.ctx, input = ctx.createGain(), g = ctx.createGain();
    input.connect(s.dry);
    g.gain.value = send; input.connect(g); g.connect(s.room);
    return input;
  }
  /* one playing of the piece: its own buses and room, so stopping silences all it scheduled */
  function musicSession(kit, out, seed, t0) {
    var ctx = kit.ctx, s = {
      kit: kit, ctx: ctx, R: seeded(seed), t0: t0, section: 0, nextSection: t0,
      voices: [], nodes: [], dead: false, emit: null, log: null, buses: ['tones', 'drone']
    };
    s.out = ctx.createGain(); s.out.connect(out);
    s.dry = ctx.createGain(); s.dry.connect(s.out);
    s.room = ctx.createConvolver(); s.room.buffer = kit.room;
    var wet = ctx.createGain(); wet.gain.value = 1; s.room.connect(wet); wet.connect(s.out);
    s.tones = musicBus(s, 0.75);
    s.drone = musicBus(s, 0.35);
    for (var i = 0; i < VOICES.length; i++) {
      var v = VOICES[i];
      s.voices.push({ lo: v.lo, hi: v.hi, period: v.period, pan: v.pan, level: v.level, next: t0 + v.at, last: Math.round((v.lo + v.hi) / 2) });
    }
    return s;
  }
  function keep(s, node, end) { s.nodes.push({ node: node, end: end }); }
  function cue(s, t, e) {
    if (s.log) s.log.push([t, e]);
    if (!s.emit) return;
    setTimeout(function () { if (!s.dead) s.emit(e); }, Math.max(0, (t - s.ctx.currentTime) * 1000));
  }
  function panTo(s, node, value, bus) {
    if (!s.ctx.createStereoPanner) { node.connect(bus); return; }
    var p = s.ctx.createStereoPanner();
    p.pan.value = value; node.connect(p); p.connect(bus);
  }

  /* one tone: it swells in over ATTACK, holds, then falls over RELEASE; the octave above blooms
     in late and leaves early, so the tone brightens as it grows and darkens as it goes */
  function tone(s, step, t, hold, level, pan) {
    var ctx = s.ctx, hz = STEPS[step], end = t + ATTACK + hold + RELEASE;
    var o = ctx.createOscillator(), air = ctx.createOscillator(), bloom = ctx.createGain(), env = ctx.createGain();
    o.setPeriodicWave(s.kit.wave); o.frequency.value = hz;
    air.frequency.value = hz * 2;
    bloom.gain.value = 0;
    bloom.gain.setValueAtTime(0, t + ATTACK * 0.5);
    bloom.gain.linearRampToValueAtTime(0.14, t + ATTACK + hold * 0.5);
    bloom.gain.linearRampToValueAtTime(0, t + ATTACK + hold + RELEASE * 0.4);
    env.gain.value = 0;
    env.gain.setValueCurveAtTime(scaled(RISE, level), t, ATTACK);
    env.gain.setValueCurveAtTime(scaled(FALL, level), t + ATTACK + hold, RELEASE);
    o.connect(env); air.connect(bloom); bloom.connect(env);
    panTo(s, env, pan, s.tones);
    o.start(t); air.start(t); o.stop(end + 0.1); air.stop(end + 0.1);
    keep(s, o, end + 0.1); keep(s, air, end + 0.1);
  }
  /* open fifths on the root through a slowly opening filter, breathing on two periods that never meet */
  function drone(s, root, from, to) {
    var ctx = s.ctx, L = 0.0225, f = ctx.createBiquadFilter(), g = ctx.createGain(), breath = ctx.createGain(), i;
    f.type = 'lowpass'; f.Q.value = 0;
    f.frequency.setValueAtTime(380, from);
    f.frequency.linearRampToValueAtTime(700, (from + to) / 2);
    f.frequency.linearRampToValueAtTime(380, to);
    g.gain.value = 0;
    g.gain.setValueCurveAtTime(CROSS_IN, from, Math.min(FADE, (to - from) / 2));
    g.gain.setValueCurveAtTime(CROSS_OUT, to - FADE, FADE);
    breath.gain.value = L;
    var lfos = [[1 / 13, 0.1], [1 / 19.7, 0.08]];
    for (i = 0; i < lfos.length; i++) {
      var lfo = ctx.createOscillator(), depth = ctx.createGain();
      lfo.frequency.value = lfos[i][0]; depth.gain.value = L * lfos[i][1];
      lfo.connect(depth); depth.connect(breath.gain);
      lfo.start(from); lfo.stop(to + 0.1); keep(s, lfo, to + 0.1);
    }
    f.connect(g); g.connect(breath); breath.connect(s.drone);
    for (i = 0; i < DRONE.length; i++) {
      var o = ctx.createOscillator(), vg = ctx.createGain();
      o.type = DRONE[i][1]; o.frequency.value = root.hz * DRONE[i][0]; vg.gain.value = DRONE[i][2];
      o.connect(vg); vg.connect(f);
      o.start(from); o.stop(to + 0.1); keep(s, o, to + 0.1);
    }
  }

  /* the chord's tone nearest a step, inside a voice's range; ties broken at random */
  function nearestTone(root, from, lo, hi, R) {
    var best = lo, bd = 99;
    for (var st = lo; st <= hi; st++) {
      if (root.tones.indexOf(st % 5) < 0) continue;
      var d = Math.abs(st - from) + R() * 0.6;
      if (d < bd) { bd = d; best = st; }
    }
    return best;
  }
  function rootAt(s, t) { var k = Math.floor((t - s.t0) / SECTION); return ROOTS[((k % 4) + 4) % 4]; }
  function scoreSection(s) {
    var k = s.section, t = s.nextSection, root = ROOTS[k % 4];
    drone(s, root, Math.max(s.t0, t - FADE / 2), t + SECTION + FADE / 2);
    cue(s, t, { kind: 'chord', root: root.degree });
    s.section = k + 1;
    s.nextSection = t + SECTION;
  }
  /* a voice steps a little from its last tone, settles on the chord under its peak, holds 1.5–4.5 s
     and comes back after its period, give or take six per cent */
  function scoreVoice(s, v) {
    var R = s.R, t = v.next, move = R() < 0.4 ? 0 : (R() < 0.5 ? -1 : 1) * (R() < 0.75 ? 1 : 2);
    var step = nearestTone(rootAt(s, t + ATTACK), v.last + move, v.lo, v.hi, R), hold = 1.5 + R() * 3;
    tone(s, step, t, hold, TONE * v.level, v.pan);
    cue(s, t, { kind: 'tone', step: step, dur: ATTACK + hold });
    v.last = step;
    v.next = t + v.period * (0.94 + R() * 0.12);
  }
  /* chords go out ahead of time (their drone fades in early), tones up to the horizon */
  function scoreUntil(s, horizon) {
    while (s.nextSection < horizon + FADE) scoreSection(s);
    for (var i = 0; i < s.voices.length; i++) while (s.voices[i].next < horizon) scoreVoice(s, s.voices[i]);
  }

  /* the one player of the page. Sound may start only after a click or key press,
     so until then a request to play waits for one */
  var MUSIC = (function () {
    var ctx = null, kit = null, master = null, s = null, timer = null, want = false, level = 0.7, hooked = false, listeners = [];
    var GESTURES = ['click', 'keydown', 'touchend'];
    function quiet(promise) { if (promise && promise.catch) promise.catch(function () {}); }
    function allowed() { var ua = navigator.userActivation; return !ua || ua.hasBeenActive; }
    function emit(e) { for (var i = 0; i < listeners.length; i++) listeners[i](e); }
    function go() {
      for (var i = 0; i < GESTURES.length; i++) document.removeEventListener(GESTURES[i], go, true);
      hooked = false;
      if (want) begin();
    }
    function wait() {
      if (hooked) return;
      hooked = true;
      for (var i = 0; i < GESTURES.length; i++) document.addEventListener(GESTURES[i], go, true);
    }
    function begin() {
      var C = window.AudioContext || window.webkitAudioContext;
      if (!C) return;
      if (!allowed()) { wait(); return; }
      if (!ctx) { ctx = new C(); master = musicChain(ctx, level); kit = musicKit(ctx); }
      /* resume every time: it also undoes a suspend that is still on its way */
      if (ctx.state !== 'running') wait();
      quiet(ctx.resume());
      if (s) return;
      s = musicSession(kit, master, 2026, ctx.currentTime + 0.12);
      s.emit = emit;
      s.out.gain.setValueAtTime(0, s.t0);
      s.out.gain.linearRampToValueAtTime(1, s.t0 + 4);
      scoreUntil(s, ctx.currentTime + 2.5);
      timer = setInterval(function () {
        if (!s) return;
        scoreUntil(s, ctx.currentTime + 2.5);
        if (s.nodes.length > 160) s.nodes = s.nodes.filter(function (x) { return x.end > ctx.currentTime; });
      }, 250);
    }
    function end() {
      if (!s) return;
      var old = s, now = ctx.currentTime;
      s = null; clearInterval(timer); timer = null; old.dead = true;
      old.out.gain.cancelScheduledValues(now);
      old.out.gain.setValueAtTime(old.out.gain.value, now);
      old.out.gain.linearRampToValueAtTime(0, now + 1.2);
      setTimeout(function () {
        for (var i = 0; i < old.nodes.length; i++) { try { old.nodes[i].node.stop(); } catch (e) { /* already done */ } }
        old.out.disconnect();
        if (!s && ctx.state === 'running') quiet(ctx.suspend());
      }, 1400);
    }
    return {
      play: function () { want = true; begin(); },
      stop: function () { want = false; end(); },
      volume: function (v) {
        level = clamp(+v || 0, 0, 1);
        if (master) master.gain.setTargetAtTime(level, ctx.currentTime, 0.15);
      },
      listen: function (fn) {
        listeners.push(fn);
        return function () { var i = listeners.indexOf(fn); if (i >= 0) listeners.splice(i, 1); };
      }
    };
  })();

  /* ── Music: renders nothing; while `playing`, «Тихий сад» sounds. One per app ── */
  function Music(p) {
    var React = window.React, playing = !!p.playing, volume = p.volume == null ? 0.7 : +p.volume;
    var cb = React.useRef(null);
    cb.current = p.onNote || null;
    React.useEffect(function () { return MUSIC.listen(function (e) { if (cb.current) cb.current(e); }); }, []);
    React.useEffect(function () { MUSIC.volume(volume); }, [volume]);
    React.useEffect(function () {
      if (!playing) return undefined;
      MUSIC.play();
      return function () { MUSIC.stop(); };
    }, [playing]);
    return null;
  }
  Music.title = MUSIC_TITLE;

  var api = {
    SplashScreen: SplashScreen,
    HomeScreen: HomeScreen,
    NewGameScreen: NewGameScreen,
    GameScreen: GameScreen,
    SolvedScreen: SolvedScreen,
    OverScreen: OverScreen,
    CalendarScreen: CalendarScreen,
    StatsScreen: StatsScreen,
    SettingsScreen: SettingsScreen,
    TutorialScreen: TutorialScreen,
    DayCard: DayCard,
    LevelPicker: LevelPicker,
    MonthGrid: MonthGrid,
    TimeChart: TimeChart,
    Segmented: Segmented,
    Music: Music,
    MusicToggle: MusicToggle,
    Board: Board,
    Cell: Cell,
    NumberPad: NumberPad,
    ToolBar: ToolBar,
    ToolButton: ToolButton,
    GameHeader: GameHeader,
    Seal: Seal,
    Difficulty: Difficulty,
    Timer: Timer,
    Icon: Icon,
    Button: Button,
    Language: Language,
    text: TEXT
  };
  var w = window;
  w.Sudoku = w.Sudoku || {};
  for (var key in api) w.Sudoku[key] = api[key];
})();
