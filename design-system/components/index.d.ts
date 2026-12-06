import type * as React from 'react';

/** Every board size from 4 to 26 that splits into equal rectangular blocks. */
export type BoardSize = 4 | 6 | 8 | 9 | 10 | 12 | 14 | 15 | 16 | 18 | 20 | 21 | 22 | 24 | 25 | 26;
/**
 * n × n values row by row: a string of base-36 characters (1–9, then a–q for 10–26; "0" or "." = empty)
 * or an array of numbers. Boards up to 9 × 9 show digits, from 10 × 10 Latin capitals (1 → A … 26 → Z).
 */
export type Digits = string | ReadonlyArray<number>;
/** Pencil marks: cell index → candidate values, e.g. { 7: [1, 5, 9] } or { 7: '159' }. */
export type Notes = Record<number, string | ReadonlyArray<number>>;
export type CellState = 'selected' | 'related' | 'same';
export type IconName = 'back' | 'forward' | 'pause' | 'play' | 'undo' | 'erase' | 'pencil' | 'hint' | 'share' | 'close' | 'calendar' | 'sliders' | 'loupe' | 'sound' | 'mute';
export type Level = 1 | 2 | 3 | 4;
/** up — elapsed, down — time left of the limit, off — no clock (the board size takes its place). */
export type TimerMode = 'up' | 'down' | 'off';
export type DayState = 'solved' | 'progress' | 'missed' | 'future';
/** The interface language: Russian (the default) or English. */
export type Lang = 'ru' | 'en';
/** Every screen carries the music switch in the centre of its top bar, so the music is one press away anywhere. */
export interface MusicSwitchProps {
  /** 'on' (default) — a speaker with two bars; 'off' — a speaker with a cross. */
  music?: 'on' | 'off';
  /** The switch was pressed: flip the setting and pass it back. Shared by every screen. */
  onMusic?: () => void;
}

export interface SplashScreenProps {
  /** Default «Судоку». */
  title?: string;
  /** Default «Цифры должны оставаться одинокими.»; an empty string hides it. */
  tagline?: string;
  /** false shows the finished seal, still — for the static system launch screen. */
  animate?: boolean;
  /** Spoken status; default «Судоку загружается». */
  label?: string;
  onClick?: () => void;
  className?: string;
}
export declare function SplashScreen(props: SplashScreenProps): React.ReactElement;

export interface HomeScreenProps extends MusicSwitchProps {
  /** The daily page: day number, month and weekday already in display form. */
  day: number;
  month: string;
  weekday: string;
  /** ISO date for the <time> element, e.g. "2026-12-04". */
  dateTime?: string;
  /** Spoken date, e.g. "Пятница, 4 декабря". */
  dateLabel?: string;
  /** One of the 72 Japanese micro-seasons, in Russian: "Желтеют мандарины". */
  season?: string;
  /** Level of the daily puzzle, shown in its label. */
  level?: Level;
  /** new → «Начать», progress → «Продолжить · 12:47», solved → quiet «Решено · 09:12», over → «Начать заново». */
  state?: 'new' | 'progress' | 'solved' | 'over';
  seconds?: number;
  streak?: number;
  solved?: number;
  /** Best time in seconds. */
  best?: number;
  title?: string;
  onPlay?: () => void;
  /** A level was picked under «Новая игра»: open NewGameScreen on that level; the board, the time and the hints are chosen there. */
  onNew?: (level: Level) => void;
  onArchive?: () => void;
  onSettings?: () => void;
  /** The two tabs under the title, above the daily puzzle: «Статистика» and «Обучение». */
  onStats?: () => void;
  onTutorial?: () => void;
  className?: string;
}
export declare function HomeScreen(props: HomeScreenProps): React.ReactElement;

export interface DayCardProps {
  day: number;
  month: string;
  weekday: string;
  season?: string;
  dateTime?: string;
  /** Spoken label of the page; default «Головоломка дня». */
  label?: string;
  className?: string;
}
export declare function DayCard(props: DayCardProps): React.ReactElement;

export interface LevelPickerProps {
  /** Selected level, drawn inverted; omit for a row of plain actions. */
  value?: Level;
  onSelect?: (level: Level) => void;
  /** Spoken group label; default «Уровень». */
  label?: string;
  className?: string;
}
export declare function LevelPicker(props: LevelPickerProps): React.ReactElement;

export interface GameScreenProps extends MusicSwitchProps {
  /** Default 9. */
  size?: BoardSize;
  givens: Digits;
  entries?: Digits;
  notes?: Notes;
  selected?: number | null;
  title?: string;
  level?: Level;
  date?: string;
  /** Elapsed for 'up', left for 'down'. */
  seconds?: number;
  timer?: TimerMode;
  paused?: boolean;
  /** Hints left, default 3; false — a game without hints: the tool is not there. */
  hints?: number | false;
  notesMode?: boolean;
  canUndo?: boolean;
  /** From 12 × 12: the board in 38px cells behind a 9 × 9 window. */
  loupe?: boolean;
  /** Values already placed n times; computed when omitted. */
  done?: ReadonlyArray<number>;
  onSelect?: (index: number) => void;
  /** A value 1…n (letters arrive as 1 = A … 26 = Z). */
  onInput?: (value: number) => void;
  onErase?: () => void;
  onUndo?: () => void;
  onNotes?: () => void;
  onHint?: () => void;
  onPause?: () => void;
  onLoupe?: () => void;
  onBack?: () => void;
  className?: string;
}
export declare function GameScreen(props: GameScreenProps): React.ReactElement;

export interface SolvedScreenProps extends MusicSwitchProps {
  size?: BoardSize;
  givens: Digits;
  solution: Digits;
  title?: string;
  caption?: string;
  date?: string;
  seconds?: number;
  /** 'off' shows the board size instead of the time. */
  timer?: TimerMode;
  /** false — a game without hints: «—». */
  hintsUsed?: number | false;
  /** Default «Новая игра». */
  nextLabel?: string;
  /** Opens NewGameScreen, set to this game's level and the last choice of board, time and hints. */
  onNew?: () => void;
  onShare?: () => void;
  onBack?: () => void;
  className?: string;
}
export declare function SolvedScreen(props: SolvedScreenProps): React.ReactElement;

/** The end of a countdown game: «Время вышло». */
export interface OverScreenProps extends MusicSwitchProps {
  /** Default «Время вышло». */
  title?: string;
  caption?: string;
  date?: string;
  /** The limit that ran out. */
  seconds?: number;
  /** Cells filled, givens included, of total. */
  filled?: number;
  total?: number;
  retryLabel?: string;
  onRetry?: () => void;
  onHome?: () => void;
  onBack?: () => void;
  className?: string;
}
export declare function OverScreen(props: OverScreenProps): React.ReactElement;

export interface DayInfo { state: DayState; seconds?: number }

export interface CalendarScreenProps extends MusicSwitchProps {
  year: number;
  /** 0–11. */
  month: number;
  days?: Record<number, DayInfo>;
  today?: number | null;
  selected?: number | null;
  /** Micro-season of the selected day. */
  season?: string;
  canPrev?: boolean;
  canNext?: boolean;
  onPrev?: () => void;
  onNext?: () => void;
  onSelect?: (day: number) => void;
  /** «Продолжить», «Решить» or «Посмотреть» under the selected day. */
  onPlay?: () => void;
  onBack?: () => void;
  className?: string;
}
export declare function CalendarScreen(props: CalendarScreenProps): React.ReactElement;

export interface MonthGridProps {
  year: number;
  month: number;
  days?: Record<number, DayInfo>;
  today?: number | null;
  selected?: number | null;
  onSelect?: (day: number) => void;
  className?: string;
}
export declare function MonthGrid(props: MonthGridProps): React.ReactElement;

export interface ChartDay {
  /** Axis and readout label, e.g. "4 дек". */
  label: string;
  seconds?: number;
  state?: 'solved' | 'progress' | 'missed';
}

export interface TimeChartProps {
  days: ReadonlyArray<ChartDay>;
  caption?: string;
  /** Plot height in px, default 120; the width is the board's 342. */
  height?: number;
  className?: string;
}
export declare function TimeChart(props: TimeChartProps): React.ReactElement;

export interface StatsScreenProps extends MusicSwitchProps {
  solved?: number;
  streak?: number;
  bestStreak?: number;
  /** Seconds. */
  best?: number;
  average?: number;
  /** Share of solved games without a hint, %. */
  noHints?: number;
  days?: ReadonlyArray<ChartDay>;
  chartCaption?: string;
  levels?: ReadonlyArray<{ level: Level; solved: number; best?: number }>;
  onBack?: () => void;
  className?: string;
}
export declare function StatsScreen(props: StatsScreenProps): React.ReactElement;

export interface SettingsScreenProps extends MusicSwitchProps {
  /** The settings hold only the app's own choices: the board, the time and the hints are chosen in NewGameScreen for each game. */
  theme?: 'light' | 'dark' | 'system';
  /**
   * The last row, below the music: «Русский» or «English», each named in itself. Without it, the language in effect
   * (from Language) is shown. Like the theme it changes at once.
   */
  lang?: Lang;
  /** An optional line under the settings; none by default. */
  note?: string;
  /**
   * The music is a row here too, «Тихий сад» or «Тишина»: the same setting as the switch in the top bar,
   * sent as onChange('music', 'on' | 'off').
   */
  onChange?: (key: 'theme' | 'music' | 'lang', value: string) => void;
  onBack?: () => void;
  className?: string;
}
export declare function SettingsScreen(props: SettingsScreenProps): React.ReactElement;

export interface NewGameScreenProps extends MusicSwitchProps {
  /** Every new game starts here. The screen opens on the last game's choice; default 9. */
  size?: BoardSize;
  /** Default 2; the level picked on the home screen. */
  level?: Level;
  /** Default 'up'. With 'down' a «Лимит» row shows under it. */
  timer?: TimerMode;
  /** Minutes for 'down': 10, 20, 30 or 60; default 20. */
  limit?: number;
  /** 'on' (default) or 'off'. */
  hints?: 'on' | 'off';
  onChange?: (key: 'size' | 'level' | 'timer' | 'limit' | 'hints', value: number | string) => void;
  /** «Начать · 9 × 9 · Средний». */
  onStart?: (game: { size: BoardSize; level: Level; timer: TimerMode; limit: number; hints: 'on' | 'off' }) => void;
  onBack?: () => void;
  /** Default «Новая игра». */
  title?: string;
  className?: string;
}
/** Every new game: board, level, time (and its limit for the countdown) and hints, then «Начать». */
export declare function NewGameScreen(props: NewGameScreenProps): React.ReactElement;

export interface Lesson {
  title: string;
  text: string;
  /** 16 digits of a 4 × 4 board. */
  givens: string;
  /** The one cell to fill, and its answer. */
  target: number;
  answer: number;
  focus: 'row' | 'col' | 'box' | 'all';
}

export interface TutorialScreenProps extends MusicSwitchProps {
  /** Starting step, 0-based. */
  step?: number;
  lessons?: ReadonlyArray<Lesson>;
  onClose?: () => void;
  /** play → «Сыграть 4 × 4», home → «На главный экран». */
  onFinish?: (where: 'play' | 'home') => void;
  className?: string;
}
export declare function TutorialScreen(props: TutorialScreenProps): React.ReactElement;

export interface SegmentedOption<V> {
  value: V; label: string; ariaLabel?: string;
  /** A sign above the label, drawn as is: the theme swatches. The other choices are plain labels. */
  glyph?: React.ReactNode;
  /** The option's own language, for a label in another one: «English» in a Russian screen. */
  lang?: string;
}

export interface SegmentedProps<V = string | number> {
  /** Spoken group label. */
  label?: string;
  value?: V;
  options: ReadonlyArray<SegmentedOption<V>>;
  /** Wrap into a grid with this many columns (16 board sizes → 4). */
  columns?: number;
  onChange?: (value: V) => void;
  className?: string;
}
export declare function Segmented<V = string | number>(props: SegmentedProps<V>): React.ReactElement;

/** A tone entering — step 0–14: ре ми соль ля си of the 3rd, 4th and 5th octaves — or a change of the drone, root 0–4. */
export type MusicEvent =
  | { kind: 'tone'; step: number; /** Seconds from the entry to the fade. */ dur: number }
  | { kind: 'chord'; root: number };

export interface MusicProps {
  /** While true, «Тихий сад» sounds; before the first click or key press on the page it waits for one. */
  playing?: boolean;
  /** 0–1, default 0.7. */
  volume?: number;
  onNote?: (event: MusicEvent) => void;
}
/** Renders nothing; one per app. No strikes and no beat: tones swell in over 3.2 s and fade over 6.5 s. Fades in over 4 s, out over 1.2 s. */
export declare function Music(props: MusicProps): null;
export declare namespace Music {
  /** The piece's name, «Тихий сад». */
  const title: string;
}

export interface MusicToggleProps {
  /** Default true. */
  on?: boolean;
  /** Without it the switch keeps its own state, as in a preview. */
  onToggle?: () => void;
  /** Accessible name, default «Музыка»; aria-pressed carries the state. */
  label?: string;
  className?: string;
}
/** The music switch: a 44 × 44 icon button whose icon carries the state — a speaker with two bars, or with a cross. Every screen puts it in the centre of its top bar. */
export declare function MusicToggle(props: MusicToggleProps): React.ReactElement;

export interface BoardProps {
  /** Default 9; every size sits on the same 342px. */
  size?: BoardSize;
  givens: Digits;
  entries?: Digits;
  notes?: Notes;
  selected?: number | null;
  /** Which haze to show around the selection; default 'all'. */
  focus?: 'all' | 'row' | 'col' | 'box' | 'none';
  /** From 10 × 10: 38px cells behind a 9 × 9 window that follows the selection. */
  loupe?: boolean;
  /** Hides every value (pause). */
  hidden?: boolean;
  /** 'double' (default) adds the outer hairline 5px outside the frame. */
  frame?: 'double' | 'single';
  label?: string;
  onSelect?: (index: number) => void;
  className?: string;
}
export declare function Board(props: BoardProps): React.ReactElement;

export interface CellProps {
  value?: number;
  given?: boolean;
  /** Board size: digits up to 9, letters from 10. */
  size?: BoardSize;
  notes?: string | ReadonlyArray<number>;
  state?: CellState | ReadonlyArray<CellState>;
  label?: string;
  index?: number;
  tabIndex?: number;
  onSelect?: () => void;
  className?: string;
  style?: React.CSSProperties;
}
export declare function Cell(props: CellProps): React.ReactElement;

export interface NumberPadProps {
  /** Default 9: up to 9 keys under the columns, more in balanced rows (26 = 9 + 8 + 9). */
  size?: BoardSize;
  done?: ReadonlyArray<number>;
  active?: number | null;
  onInput?: (value: number) => void;
  className?: string;
}
export declare function NumberPad(props: NumberPadProps): React.ReactElement;

export interface ToolBarProps {
  canUndo?: boolean;
  canErase?: boolean;
  notes?: boolean;
  /** Hints left, shown in the label; 0 disables the tool; false — a game without hints: three tools. Default 3. */
  hints?: number | false;
  onUndo?: () => void;
  onErase?: () => void;
  onNotes?: () => void;
  onHint?: () => void;
  className?: string;
}
export declare function ToolBar(props: ToolBarProps): React.ReactElement;

export interface ToolButtonProps {
  icon: IconName;
  label: string;
  toggle?: boolean;
  active?: boolean;
  disabled?: boolean;
  onClick?: () => void;
  className?: string;
}
export declare function ToolButton(props: ToolButtonProps): React.ReactElement;

export interface GameHeaderProps extends MusicSwitchProps {
  title?: string;
  date?: string;
  level?: Level;
  size?: BoardSize;
  seconds?: number;
  timer?: TimerMode;
  paused?: boolean;
  /** From 12 × 12 the loupe toggle stands beside the music switch, the pair on the centre axis. */
  loupe?: boolean;
  onLoupe?: () => void;
  onBack?: () => void;
  onPause?: () => void;
  className?: string;
}
export declare function GameHeader(props: GameHeaderProps): React.ReactElement;

export interface SealProps {
  /** Side in px: 24 in navigation, 40 on the final screens, 114 on the splash. */
  size?: number;
  variant?: 'solid' | 'outline';
  label?: string;
  className?: string;
}
export declare function Seal(props: SealProps): React.ReactElement;

export interface DifficultyProps { level?: Level; className?: string }
export declare function Difficulty(props: DifficultyProps): React.ReactElement;

export interface TimerProps { seconds?: number; paused?: boolean; className?: string }
export declare function Timer(props: TimerProps): React.ReactElement;

export interface IconProps { name: IconName; size?: number; label?: string; className?: string }
export declare function Icon(props: IconProps): React.ReactElement;

export interface LanguageProps {
  /** 'ru' (default) or 'en': the one chosen in the settings; at the first start, the phone's language. */
  lang?: Lang;
  children?: React.ReactNode;
}
/** Sets the language once, at the root of the app: every screen and part below reads it; no screen takes it as a prop. */
export declare function Language(props: LanguageProps): React.ReactElement;

/**
 * The words of every screen: one dictionary per language with the same keys, so a mobile app can carry them over
 * into its own string files. Phrases with numbers are functions.
 */
export interface SudokuText {
  lang: Lang;
  /** The language named in itself: «Русский», «English». */
  langName: string;
  /** «Лёгкий» … «Мастер» / 'Easy' … 'Master'. */
  levels: Record<Level, string>;
  /** January … December. */
  months: ReadonlyArray<string>;
  /** Monday … Sunday. */
  weekdays: ReadonlyArray<string>;
  /** (4, 11) → «4 декабря» / 'December 4'; the month counts from 0. */
  dayMonth(day: number, month: number): string;
  /** Four tutorial steps: title and text. */
  lessons: ReadonlyArray<{ title: string; text: string }>;
  /** Every other word or phrase by key: daily, newGame, settings, rowCol(row, col), stepOf(step, total) … */
  [key: string]: unknown;
}
export declare const text: Readonly<Record<Lang, SudokuText>>;

export interface ButtonProps extends React.ButtonHTMLAttributes<HTMLButtonElement> {
  variant?: 'sumi' | 'quiet';
}
export declare function Button(props: ButtonProps): React.ReactElement;

declare global {
  interface Window {
    Sudoku: {
      SplashScreen: typeof SplashScreen; HomeScreen: typeof HomeScreen; NewGameScreen: typeof NewGameScreen;
      GameScreen: typeof GameScreen; SolvedScreen: typeof SolvedScreen;
      OverScreen: typeof OverScreen; CalendarScreen: typeof CalendarScreen; StatsScreen: typeof StatsScreen;
      SettingsScreen: typeof SettingsScreen; TutorialScreen: typeof TutorialScreen;
      DayCard: typeof DayCard; LevelPicker: typeof LevelPicker; MonthGrid: typeof MonthGrid; TimeChart: typeof TimeChart;
      Segmented: typeof Segmented; Music: typeof Music; MusicToggle: typeof MusicToggle; Board: typeof Board; Cell: typeof Cell;
      NumberPad: typeof NumberPad; ToolBar: typeof ToolBar; ToolButton: typeof ToolButton; GameHeader: typeof GameHeader;
      Seal: typeof Seal; Difficulty: typeof Difficulty; Timer: typeof Timer;
      Icon: typeof Icon; Button: typeof Button; Language: typeof Language; text: typeof text;
    };
  }
}
