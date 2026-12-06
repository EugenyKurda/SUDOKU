# Writes the previews for the new screens and parts, and the screen map page.
# Generates the screen and part previews in design-system/components/*/preview.html.
# Run from anywhere: python3 tools/gen_previews.py
import json, pathlib
HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parent / 'design-system' / 'components'
FONT = '<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Geologica:wght@300;400;500&display=swap">'

PHONE_CSS = '''  body { background-color: var(--kasumi); }
  .stage { display: grid; grid-template-columns: repeat(2, auto); justify-content: center; gap: 48px; padding: 40px 24px 32px; }
  .shot { display: flex; flex-direction: column; align-items: center; gap: 14px; margin: 0; }
  /* the phone carries its own theme; the caption stays in the page's */
  .device { padding: 9px; border: var(--stroke-cell) solid var(--sen); border-radius: 64px; background-color: var(--kami-ban); }
  .screen { position: relative; display: flex; flex-direction: column; width: 390px; height: 844px; border-radius: 55px; overflow: hidden; background-color: var(--kami); box-shadow: 0 0 0 1px var(--kage); }
  .inset { flex: none; height: 50px; }
  .app { flex: 1; min-height: 0; display: flex; }
  .home { flex: none; display: flex; align-items: center; justify-content: center; height: 30px; }
  .home::after { content: ""; width: 134px; height: 4px; background-color: var(--sumi); }
  .caption { display: flex; flex-direction: column; align-items: center; gap: 2px; color: var(--usuzumi); }
  .caption b { font-weight: 500; color: var(--sumi); }'''

PHONE_JS = '''  function Phone(p) {
    return h('figure', { className: 'shot' },
      h('div', { className: 'device', 'data-theme': p.theme },
        h('div', { className: 'screen' },
          h('div', { className: 'inset', 'aria-hidden': 'true' }),
          h('div', { className: 'app' }, p.children),
          h('div', { className: 'home', 'aria-hidden': 'true' }))),
      h('figcaption', { className: 'caption' },
        h('b', { className: 'ui-label' }, p.title),
        h('span', { className: 'ui-label' }, p.note)));
  }'''

# shared data for the archive and the record
DATA = '''  var NOV = { 1: 534, 2: 612, 3: 701, 4: 455, 5: 820, 7: 588, 8: 476, 9: 903, 10: 642, 11: 517, 12: 733, 14: 498, 15: 615,
    16: 560, 17: 702, 18: 649, 19: 531, 20: 868, 22: 612, 23: 488, 24: 731, 25: 401, 26: 655, 27: 540, 28: 902, 29: 577, 30: 463 };
  var DEC = { 1: 698, 2: 815, 3: 590 };
  /* the app's own data in both languages; the words of the screens come from Sudoku.text */
  var SEASONS = [
    [10, 1, 'Моросят дожди', 'Light rains fall'], [10, 2, 'Желтеют клёны и плющ', 'Maples and ivy turn yellow'],
    [10, 7, 'Расцветают камелии', 'Camellias bloom'], [10, 12, 'Земля начинает мёрзнуть', 'The land begins to freeze'],
    [10, 17, 'Расцветают нарциссы', 'Daffodils bloom'], [10, 22, 'Радуги прячутся', 'Rainbows hide'],
    [10, 27, 'Северный ветер срывает листья', 'North wind strips the leaves'],
    [11, 2, 'Желтеют мандарины', 'Mandarins turn yellow'], [11, 7, 'Холодает, приходит зима', 'Cold sets in, winter begins'],
    [11, 12, 'Медведи уходят в берлоги', 'Bears hide in their dens'], [11, 17, 'Лосось идёт на нерест', 'Salmon swim upstream'],
    [11, 22, 'Прорастает черноголовка', 'Self-heal sprouts'], [11, 27, 'Олени сбрасывают рога', 'Deer shed their antlers']
  ];
  function season(m, d, lang) { var k = lang === 'en' ? 3 : 2, out = ''; SEASONS.forEach(function (s) { if (m > s[0] || (m === s[0] && d >= s[1])) out = s[k]; }); return out; }
  function shortDay(d, m, lang) { return lang === 'en' ? ['Nov', 'Dec'][m - 10] + ' ' + d : d + ' ' + ['ноя', 'дек'][m - 10]; }
  function monthDays(m) {
    var days = {};
    if (m === 10) {
      for (var d = 1; d <= 30; d++) days[d] = NOV[d] ? { state: 'solved', seconds: NOV[d] } : { state: 'missed' };
      days[13] = { state: 'progress', seconds: 312 };
    } else {
      for (var k = 1; k <= 3; k++) days[k] = { state: 'solved', seconds: DEC[k] };
      days[4] = { state: 'progress', seconds: 767 };
      for (var f = 5; f <= 31; f++) days[f] = { state: 'future' };
    }
    return days;
  }
  function chartDays(lang) {
    var out = [];
    for (var d = 21; d <= 30; d++) out.push({ label: shortDay(d, 10, lang), state: NOV[d] ? 'solved' : 'missed', seconds: NOV[d] });
    for (var k = 1; k <= 3; k++) out.push({ label: shortDay(k, 11, lang), state: 'solved', seconds: DEC[k] });
    out.push({ label: shortDay(4, 11, lang), state: 'progress', seconds: 767 });
    return out;
  }
  var LEVELS = [{ level: 1, solved: 52, best: 252 }, { level: 2, solved: 61, best: 401 }, { level: 3, solved: 29, best: 750 }, { level: 4, solved: 6, best: 1445 }];'''

def screen_preview(name, subtitle, body, notes):
    themes = json.dumps([['light', 'Бумага', notes[0]], ['dark', 'Лак', notes[1]]], ensure_ascii=False)
    return f'''<!-- @dsCard group="Экраны" height=980 width=940 subtitle="{subtitle}" -->
<!doctype html>
<html lang="ru">
<head>
<meta charset="utf-8">
<title>{name} — preview</title>
{FONT}
<style>
{PHONE_CSS}
</style>
</head>
<body>
<div id="root" class="stage"></div>
<script>
  var S = window.Sudoku, h = React.createElement;
{DATA}
{body}
{PHONE_JS}

  var THEMES = {themes};
  ReactDOM.createRoot(document.getElementById('root')).render(h(React.Fragment, null, THEMES.map(function (v) {{
    return h(Phone, {{ key: v[0], theme: v[0], title: v[1], note: v[2] }}, h(Screen, {{ theme: v[0] }}));
  }})));
</script>
</body>
</html>
'''

def part_preview(name, group, height, subtitle, style, body, width=None):
    w = f' width={width}' if width else ''
    return f'''<!-- @dsCard group="{group}" height={height}{w} subtitle="{subtitle}" -->
<!doctype html>
<html lang="ru">
<head>
<meta charset="utf-8">
<title>{name} — preview</title>
{FONT}
<style>{style}</style>
</head>
<body>
<div id="root" class="sd-demo"></div>
<script>
  var S = window.Sudoku, h = React.createElement;
{body}
</script>
</body>
</html>
'''

def write(name, text):
    d = ROOT / name
    d.mkdir(exist_ok=True)
    (d / 'preview.html').write_text(text, encoding='utf-8')
    print(name, len(text.encode()))

# ── screens ─────────────────────────────────────────
write('OverScreen', screen_preview('OverScreen',
  'Партия окончена: в игре «На время» вышел лимит. Печать контуром, итоги — лимит и заполненные клетки — и два пути: заново или на главный экран',
  '''  function Screen(p) {
    return p.theme === 'light'
      ? h(S.OverScreen, { date: '4 декабря', seconds: 600, filled: 61, total: 81 })
      : h(S.OverScreen, { caption: 'Новая игра', date: '16 × 16', seconds: 1200, filled: 188, total: 256 });
  }''', ['головоломка дня на 10 минут', '16 × 16 на 20 минут']))

write('CalendarScreen', screen_preview('CalendarScreen',
  'Архив головоломок дня: месяц на линиях поля, решённые дни залиты, начатые с квадратом, сегодня в рамке — нажмите день',
  '''  function Screen(p) {
    var s = React.useState(p.theme === 'light' ? { month: 11, selected: 4 } : { month: 10, selected: 13 }), cal = s[0], set = s[1];
    return h(S.CalendarScreen, {
      year: 2026, month: cal.month, days: monthDays(cal.month), today: cal.month === 11 ? 4 : null,
      selected: cal.selected, season: season(cal.month, cal.selected),
      canPrev: cal.month > 10, canNext: cal.month < 11,
      onPrev: function () { set({ month: 10, selected: 13 }); },
      onNext: function () { set({ month: 11, selected: 4 }); },
      onSelect: function (d) { set({ month: cal.month, selected: d }); }
    });
  }''', ['декабрь · сегодня начато', 'ноябрь · 13-е начато']))

write('StatsScreen', screen_preview('StatsScreen',
  'Статистика: итоги, время головоломки дня за 14 дней — наведите на столбец — и четыре уровня',
  '''  function Screen() {
    return h(S.StatsScreen, { solved: 148, streak: 12, bestStreak: 31, best: 252, average: 552, noHints: 64, levels: LEVELS, days: chartDays() });
  }''', ['тушь на рисовой бумаге', 'белила на чёрном лаке']))

write('SettingsScreen', screen_preview('SettingsScreen',
  'Настройки приложения: тема, музыка и язык — всё меняется сразу. Музыка — та же, что у выключателя в шапке. Поле, время и подсказки выбираются в начале каждой партии. Всё переключается',
  '''  function Screen(p) {
    var s = React.useState(p.theme === 'light'
      ? { theme: 'system', music: 'on', lang: 'ru' }
      : { theme: 'dark', music: 'off', lang: 'en' }), st = s[0], set = s[1];
    return h(S.Language, { lang: st.lang }, h(S.SettingsScreen, {
      theme: st.theme, music: st.music, lang: st.lang,
      onChange: function (key, v) { var o = Object.assign({}, st); o[key] = v; set(o); },
      onMusic: function () { set(Object.assign({}, st, { music: st.music === 'off' ? 'on' : 'off' })); }
    }));
  }''', ['по умолчанию · «Авто», «Тихий сад», русский', 'English · «Лак», тишина']))

write('NewGameScreen', screen_preview('NewGameScreen',
  'Новая игра: поле, уровень, время и подсказки — с этого экрана начинается каждая партия. Он открывается на прошлом выборе, лимит появляется только у «На время». Всё переключается',
  '''  function Screen(p) {
    var s = React.useState(p.theme === 'light'
      ? { size: 9, level: 2, timer: 'up', limit: 20, hints: 'on' }
      : { size: 16, level: 3, timer: 'down', limit: 30, hints: 'off' }), st = s[0], set = s[1];
    return h(S.NewGameScreen, {
      size: st.size, level: st.level, timer: st.timer, limit: st.limit, hints: st.hints,
      onChange: function (key, v) { var o = Object.assign({}, st); o[key] = v; set(o); }
    });
  }''', ['9 × 9 · Средний · секундомер · с подсказками', '16 × 16 · Сложный · 30 минут · без подсказок']))

write('SolvedScreen', screen_preview('SolvedScreen',
  'Финал: печать, итог и одна кнопка. «Новая игра» открывает выбор следующей партии на том же уровне',
  '''  var GIVENS = '300607002007020006060000703000060070000438000010070000509000060200040500800301004';
  var SOLUTION = '354617892987523146162894753493165278725438619618279435549782361231946587876351924';
  function Screen(p) {
    return p.theme === 'light'
      ? h(S.SolvedScreen, { givens: GIVENS, solution: SOLUTION, date: '4 декабря', seconds: 1112, hintsUsed: 1 })
      : h(S.SolvedScreen, { givens: GIVENS, solution: SOLUTION, date: '4 декабря', seconds: 1112, hintsUsed: false });
  }''', ['время и одна подсказка', 'партия без подсказок — прочерк']))

write('TutorialScreen', screen_preview('TutorialScreen',
  'Обучение на поле 4 × 4: строка, столбец, квадрат и всё вместе. Шаги отмечены над заголовком. Ответьте цифрой — неверная объясняет, где повтор',
  '''  function Screen(p) {
    return h(S.TutorialScreen, { step: p.theme === 'light' ? 0 : 2 });
  }''', ['шаг 1 · строка', 'шаг 3 · квадрат']))

# ── parts ───────────────────────────────────────────
write('MonthGrid', part_preview('MonthGrid', 'Архив и статистика', 470,
  'Месяц на линиях поля: квадратные дни, неделя с понедельника; решено — заливка, начато — квадрат, сегодня — рамка',
  '.sd-demo { flex-direction: column; align-items: center; }',
  DATA + '''
  function Live() {
    var s = React.useState(4), sel = s[0], set = s[1];
    return h(S.MonthGrid, { year: 2026, month: 11, days: monthDays(11), today: 4, selected: sel, onSelect: set });
  }
  ReactDOM.createRoot(document.getElementById('root')).render(h('div', { className: 'sd-demo-item' },
    h(Live), h('span', { className: 'sd-demo-cap ui-label' }, 'Декабрь 2026 · будущие дни закрыты')));'''))

write('TimeChart', part_preview('TimeChart', 'Архив и статистика', 280,
  'Один ряд: время головоломки дня по дням. Прямые столбцы на тихой базовой линии, пунктир — среднее; наведение и фокус называют день',
  '.sd-demo { flex-direction: column; align-items: center; }',
  DATA + '''
  ReactDOM.createRoot(document.getElementById('root')).render(h('div', { className: 'sd-demo-item' },
    h(S.TimeChart, { days: chartDays(), caption: 'Головоломка дня · 14 дней' }),
    h('span', { className: 'sd-demo-cap ui-label' }, 'Пропуск — черта у основания, идущая партия — контур')));'''))

write('Segmented', part_preview('Segmented', 'Ввод', 470,
  'Равные ячейки на ширине поля, волосяные линии между ними, выбранная — инверсия. В виде сетки — 16 размеров поля',
  '.sd-demo { flex-direction: column; align-items: center; gap: 28px; }',
  '''  var SIZES = [4, 6, 8, 9, 10, 12, 14, 15, 16, 18, 20, 21, 22, 24, 25, 26];
  function swatch(t) { return h('span', { className: 'sd-swatch', 'data-theme': t }); }
  function Demo(p) {
    var s = React.useState(p.value), v = s[0], set = s[1];
    return h('div', { className: 'sd-demo-item' },
      h(S.Segmented, { label: p.label, value: v, columns: p.columns, options: p.options, onChange: set }),
      h('span', { className: 'sd-demo-cap ui-label' }, p.cap));
  }
  ReactDOM.createRoot(document.getElementById('root')).render(h(React.Fragment, null,
    h(Demo, { label: 'Время', value: 'up', cap: 'Три варианта в строку',
      options: [{ value: 'up', label: 'Секундомер' }, { value: 'down', label: 'На время' }, { value: 'off', label: 'Без времени' }] }),
    h(Demo, { label: 'Тема', value: 'light', cap: 'С глифом: образец темы над подписью',
      options: [{ value: 'light', label: 'Бумага', glyph: swatch('light') }, { value: 'dark', label: 'Лак', glyph: swatch('dark') },
        { value: 'system', label: 'Авто', glyph: h('span', { className: 'sd-swatch-pair' }, swatch('light'), swatch('dark')) }] }),
    h(Demo, { label: 'Поле', value: 9, columns: 4, cap: 'Сеткой 4 × 4: шестнадцать размеров от 4 × 4 до 26 × 26',
      options: SIZES.map(function (n) { return { value: n, label: n + ' × ' + n }; }) })));'''))

# ── updated previews ────────────────────────────────
write('NumberPad', part_preview('NumberPad', 'Ввод', 560,
  'До 9 знаков клавиши стоят под столбцами поля; дальше — ряды, ровные по обеим осям: 16 = 8 + 8, 26 = 9 + 8 + 9',
  '.sd-demo { flex-direction: column; align-items: center; gap: 24px; }',
  '''  function item(el, cap) { return h('div', { className: 'sd-demo-item' }, el, h('span', { className: 'sd-demo-cap ui-label' }, cap)); }
  ReactDOM.createRoot(document.getElementById('root')).render(h(React.Fragment, null,
    item(h(S.NumberPad, { done: [4, 7] }), '9 × 9 · обычный ввод, 4 и 7 отыграны'),
    item(h(S.NumberPad, { size: 4, active: 3 }), '4 × 4 · сначала цифра, выбрана 3'),
    item(h(S.NumberPad, { size: 16, done: [3] }), '16 × 16 · буквы A–P в два ряда, C отыграна'),
    item(h(S.NumberPad, { size: 26 }), '26 × 26 · весь алфавит в три ряда')));'''))

icon_names = [['back', 'Назад'], ['forward', 'Вперёд'], ['pause', 'Пауза'], ['play', 'Продолжить'], ['undo', 'Отменить'], ['erase', 'Стереть'], ['pencil', 'Заметки'], ['hint', 'Подсказка'], ['share', 'Поделиться'], ['close', 'Закрыть'], ['calendar', 'Архив'], ['sliders', 'Настройки'], ['loupe', 'Лупа'], ['sound', 'Музыка'], ['mute', 'Без музыки']]
write('Icon', f'''<!-- @dsCard group="Знаки" height=190 subtitle="Сетка 24px, линия 1.25px, прямые срезы и острые углы" -->
<!doctype html>
<html lang="ru">
<head>
<meta charset="utf-8">
<title>Icon — preview</title>
{FONT}
<style>.sd-demo {{ gap: 28px; }}</style>
</head>
<body>
<div id="root" class="sd-demo"></div>
<script>
  var S = window.Sudoku, h = React.createElement;

  var names = {json.dumps(icon_names, ensure_ascii=False)};
  ReactDOM.createRoot(document.getElementById('root')).render(h(React.Fragment, null, names.map(function (n) {{
    return h('div', {{ key: n[0], className: 'sd-demo-item' }}, h(S.Icon, {{ name: n[0] }}), h('span', {{ className: 'sd-demo-cap ui-label' }}, n[1]));
  }})));
</script>
</body>
</html>
''')

# ── the language: one screen in Russian and in English, following the page theme ──
write('Language', f'''<!-- @dsCard group="Язык" height=980 width=940 subtitle="Главный экран на русском и английском. Язык выбирается в настройках — при первом запуске это язык телефона — и задаётся один раз в корне приложения; слова всех экранов лежат в Sudoku.text" -->
<!doctype html>
<html lang="ru">
<head>
<meta charset="utf-8">
<title>Language — preview</title>
{FONT}
<style>
{PHONE_CSS}
</style>
</head>
<body>
<div id="root" class="stage"></div>
<script>
  var S = window.Sudoku, h = React.createElement;
{DATA}
{PHONE_JS}

  /* the app's data — month, weekday, season — comes in the same language as the screens */
  function Home(p) {{
    var T = S.text[p.lang];
    return h(S.HomeScreen, {{ day: 4, month: T.months[11], weekday: T.weekdays[4], season: season(11, 4, p.lang),
      level: 2, state: 'progress', seconds: 767, streak: 12, solved: 148, best: 252 }});
  }}
  var LANGS = [['ru', 'Русский', 'по умолчанию'], ['en', 'English', 'Language lang="en"']];
  ReactDOM.createRoot(document.getElementById('root')).render(h(React.Fragment, null, LANGS.map(function (v) {{
    return h(Phone, {{ key: v[0], title: v[1], note: v[2] }}, h(S.Language, {{ lang: v[0] }}, h(Home, {{ lang: v[0] }})));
  }})));
</script>
</body>
</html>
''')

# ── the screen map: ten screens on a 5 × 2 grid, following the page theme ──
write('ScreenMap', f'''<!-- @dsCard group="Прототип" page height=1010 width=1060 subtitle="Десять экранов на сетке 5 × 2 в порядке пути: от загрузки до обучения, на русском или английском. Музыка выключается в центре шапки любого из них. Живой путь — в «Прототипе»" -->
<!doctype html>
<html lang="ru">
<head>
<meta charset="utf-8">
<title>Карта экранов — Судоку</title>
{FONT}
<style>
  body {{ background-color: var(--kasumi); }}
  .lang {{ display: flex; justify-content: center; padding: 40px 24px 0; }}
  .lang .sd-seg {{ width: 264px; }}
  .map {{ display: grid; grid-template-columns: repeat(5, auto); justify-content: center; gap: 36px 40px; padding: 36px 24px 40px; }}
  .shot {{ display: flex; flex-direction: column; align-items: center; gap: 12px; margin: 0; }}
  /* a 410 × 864 phone at 0.4 */
  .frame {{ width: 164px; height: 345.6px; }}
  .device {{ width: 410px; height: 864px; padding: 9px; box-sizing: border-box; border: var(--stroke-cell) solid var(--sen); border-radius: 64px; background-color: var(--kami-ban); transform: scale(0.4); transform-origin: 0 0; pointer-events: none; }}
  .screen {{ position: relative; display: flex; flex-direction: column; width: 390px; height: 844px; border-radius: 55px; overflow: hidden; background-color: var(--kami); box-shadow: 0 0 0 1px var(--kage); }}
  .inset {{ flex: none; height: 50px; }}
  .app {{ flex: 1; min-height: 0; display: flex; }}
  .home {{ flex: none; display: flex; align-items: center; justify-content: center; height: 30px; }}
  .home::after {{ content: ""; width: 134px; height: 4px; background-color: var(--sumi); }}
  .full {{ position: absolute; inset: 0; display: flex; }}
  .caption {{ display: flex; flex-direction: column; align-items: center; gap: 2px; max-width: 164px; color: var(--usuzumi); text-align: center; }}
  .caption b {{ font-weight: 500; color: var(--sumi); }}
</style>
</head>
<body>
<div id="root"></div>
<script>
  var S = window.Sudoku, h = React.createElement;
{DATA}
  var DAILY_G = '300607002007020006060000703000060070000438000010070000509000060200040500800301004';
  var DAILY_S = '354617892987523146162894753493165278725438619618279435549782361231946587876351924';
  var DAILY_E = '004000000000000040100804000400000008720000000600000400040702000031006007070050900';

  /* the app's data in the language of the screens: dates, the season, the chart */
  function screens(lang) {{
    var T = S.text[lang], date = T.dayMonth(4, 11), now = season(11, 4, lang);
    return [
      ['Загрузка', 'печать наливается тушью', h(S.SplashScreen, {{ animate: false }}), true],
      ['Главный', 'лист дня, новая игра, серия', h(S.HomeScreen, {{ day: 4, month: T.months[11], weekday: T.weekdays[4], season: now, level: 2, state: 'progress', seconds: 767, streak: 12, solved: 148, best: 252 }})],
      ['Новая игра', 'поле, уровень, время, подсказки', h(S.NewGameScreen, {{ size: 9, level: 2 }})],
      ['Игра', 'поле, инструменты, клавиши', h(S.GameScreen, {{ givens: DAILY_G, entries: DAILY_E, selected: 37, level: 2, date: date, seconds: 767, hints: 3 }})],
      ['Решено', 'итоги и следующая партия', h(S.SolvedScreen, {{ givens: DAILY_G, solution: DAILY_S, date: date, seconds: 1002, hintsUsed: 1 }})],
      ['Не решено', 'время вышло', h(S.OverScreen, {{ date: date, seconds: 600, filled: 61, total: 81 }})],
      ['Архив', 'головоломки дня по месяцам', h(S.CalendarScreen, {{ year: 2026, month: 11, days: monthDays(11), today: 4, selected: 4, season: now, canNext: false }})],
      ['Статистика', 'итоги, 14 дней, уровни', h(S.StatsScreen, {{ solved: 148, streak: 12, bestStreak: 31, best: 252, average: 552, noHints: 64, levels: LEVELS, days: chartDays(lang) }})],
      ['Настройки', 'тема, музыка, язык', h(S.SettingsScreen, {{ theme: 'system' }})],
      ['Обучение', 'четыре шага на 4 × 4', h(S.TutorialScreen, {{}})]
    ];
  }}
  function ScreenMap() {{
    var st = React.useState('ru'), lang = st[0], setLang = st[1];
    return h(React.Fragment, null,
      h('div', {{ className: 'lang' }}, h(S.Segmented, {{
        label: 'Язык экранов', value: lang, onChange: setLang,
        options: [{{ value: 'ru', label: 'Русский' }}, {{ value: 'en', label: 'English' }}]
      }})),
      h(S.Language, {{ lang: lang }}, h('div', {{ className: 'map' }}, screens(lang).map(function (s, i) {{
        return h('figure', {{ key: i, className: 'shot' }},
          h('div', {{ className: 'frame' }},
            h('div', {{ className: 'device', 'aria-hidden': 'true' }},
              h('div', {{ className: 'screen' }},
                s[3] ? h('div', {{ className: 'full' }}, s[2]) : null,
                h('div', {{ className: 'inset' }}),
                h('div', {{ className: 'app' }}, s[3] ? null : s[2]),
                h('div', {{ className: 'home' }})))),
          h('figcaption', {{ className: 'caption' }},
            h('b', {{ className: 'ui-label' }}, (i + 1) + ' · ' + s[0]),
            h('span', {{ className: 'ui-label' }}, s[1])));
      }}))));
  }}
  ReactDOM.createRoot(document.getElementById('root')).render(h(ScreenMap));
</script>
</body>
</html>
''')
