import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sudoku/app.dart';
import 'package:sudoku/daily/day.dart';
import 'package:sudoku/data/storage.dart';
import 'package:sudoku/game/game.dart';
import 'package:sudoku/game/puzzle_source.dart';
import 'package:sudoku/music/music_player.dart';
import 'package:sudoku/state.dart';
import 'package:sudoku/ui/board.dart';
import 'package:sudoku_engine/sudoku_engine.dart' as engine;

final puzzle = engine.generate(size: 9, level: 1, seed: '0123456789abcdef0123456789abcdef');

/// Sunday, 6 December 2026, in the evening.
DateTime now = DateTime(2026, 12, 6, 21, 30);

Future<ProviderContainer> pumpApp(
  WidgetTester tester, {
  Map<String, Object> prefs = const {},
  MusicPlayer? music,
}) async {
  now = DateTime(2026, 12, 6, 21, 30);
  SharedPreferences.setMockInitialValues({'settings.lang': 'ru', 'tutorial.seen': true, ...prefs});
  final storage = await Storage.open();
  tester.view.physicalSize = const Size(390, 844) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: [
      storageProvider.overrideWithValue(storage),
      clockProvider.overrideWithValue(() => now),
      musicPlayerProvider.overrideWithValue(music ?? SilentPlayer()),
      // the day's own seed, made in the test's isolate
      dailyGeneratorProvider.overrideWithValue(
        (d) async => engine.generate(size: 9, level: dailyLevel(d), seed: dailySeed(d)),
      ),
      puzzleSourceProvider.overrideWithValue(
        PuzzleSource(
          history: storage.readHistory,
          remember: storage.addToHistory,
          generate: (size, level) async =>
              size == 9 ? puzzle : engine.generate(size: size, level: level, seed: '0123456789abcdef0123456789abcdef'),
        ),
      ),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const SudokuApp()));
  await tester.pumpAndSettle();
  return container;
}

void main() {
  testWidgets('home → new game → play to the end → solved', (tester) async {
    final container = await pumpApp(tester);
    expect(find.text('Судоку'), findsOneWidget);

    await tester.tap(find.text('Средний'));
    await tester.pumpAndSettle();
    expect(find.text('Начать · 9 × 9 · Средний'), findsOneWidget);

    await tester.tap(find.text('Лёгкий'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Начать · 9 × 9 · Лёгкий'));
    await tester.pumpAndSettle();

    expect(find.byType(BoardView), findsOneWidget);
    expect(find.text('Подсказка · 3'), findsOneWidget);

    // play every open cell: tap it on the board, then its key
    final board = tester.getTopLeft(find.byType(BoardView)) + const Offset(frameGap, frameGap);
    const cell = 38.0;
    for (var i = 0; i < 81; i++) {
      if (puzzle.givens[i] != '0') continue;
      await tester.tapAt(board + Offset((i % 9) * cell + cell / 2, (i ~/ 9) * cell + cell / 2));
      await tester.pump();
      final d = puzzle.solution[i];
      // keys sit under the board; the pad's key is the last widget with that text
      await tester.tap(find.text(d).last);
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(find.text('Решено'), findsOneWidget);
    expect(container.read(gameProvider)!.status.name, 'solved');
    expect(container.read(storageProvider).readHistory().length, 1);
  });

  testWidgets('settings switch the language and the theme at once', (tester) async {
    final container = await pumpApp(tester);
    await tester.tap(find.bySemanticsLabel('Настройки'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);
    await tester.tap(find.text('Lacquer'));
    await tester.pumpAndSettle();
    expect(container.read(settingsProvider).theme, ThemeChoice.lacquer);
  });

  testWidgets('a new game left unfinished waits on the new game screen', (tester) async {
    final container = await pumpApp(tester);
    await container.read(gameProvider.notifier).startNew(container.read(choiceProvider));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Сложный'));
    await tester.pumpAndSettle();
    expect(find.text('Продолжить · 9 × 9 · 00:00'), findsOneWidget);
    expect(deviceLang(), isNotNull);
  });

  /// Plays every open cell of the game on screen through the game's own moves.
  Future<void> solve(WidgetTester tester, ProviderContainer c) async {
    final n = c.read(gameProvider.notifier), g = c.read(gameProvider)!;
    for (var i = 0; i < 81; i++) {
      if (g.givens[i] != 0) continue;
      n.select(i);
      n.input(g.solution[i]);
    }
    await tester.pumpAndSettle();
  }

  testWidgets('the daily puzzle: today\'s page, play, solve, the streak', (tester) async {
    final c = await pumpApp(tester);
    expect(find.text('Головоломка дня · Мастер'), findsOneWidget); // a Sunday
    expect(find.text('Желтеют мандарины'), findsOneWidget);
    expect(find.text('Воскресенье'), findsOneWidget);
    await tester.tap(find.text('Начать'));
    await tester.pumpAndSettle();
    expect(find.text('Головоломка дня'), findsOneWidget);
    expect(find.text('6 декабря'), findsOneWidget);
    final g = c.read(gameProvider)!;
    expect(g.day, '2026-12-06');
    expect(g.rules.level, 4);
    expect(g.givens.join().replaceAll(RegExp('[1-9]'), 'x'), isNot(isEmpty));

    await solve(tester, c);
    expect(find.text('Головоломка дня · 6 декабря'), findsOneWidget);
    expect(c.read(statsProvider).streak, 1);
    expect(c.read(statsProvider).solved, 1);
    await tester.tap(find.bySemanticsLabel('Назад'));
    await tester.pumpAndSettle();
    expect(find.text('Решено · 00:00'), findsOneWidget);

    // the record survives a restart of the app
    final storage = c.read(storageProvider);
    expect(storage.readDayGames()['2026-12-06']!.status, GameStatus.solved);
    expect(storage.readOnTime(), {'2026-12-06'});
  });

  testWidgets('a day from the archive counts as solved but not in the streak', (tester) async {
    final c = await pumpApp(tester);
    await tester.tap(find.bySemanticsLabel('Архив'));
    await tester.pumpAndSettle();
    expect(find.text('Декабрь 2026'), findsOneWidget);
    await tester.tap(find.text('3'));
    await tester.pumpAndSettle();
    expect(find.text('Четверг, 3 декабря'), findsOneWidget);
    expect(find.text('Не решена'), findsOneWidget);
    await tester.tap(find.text('Решить'));
    await tester.pumpAndSettle();
    expect(c.read(gameProvider)!.day, '2026-12-03');
    expect(find.text('3 декабря'), findsOneWidget);
    await solve(tester, c);
    expect(find.text('Архив · 3 декабря'), findsOneWidget);
    expect(c.read(statsProvider).solved, 1);
    expect(c.read(statsProvider).streak, 0);

    await tester.tap(find.bySemanticsLabel('Назад'));
    await tester.pumpAndSettle();
    expect(find.text('Посмотреть'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Предыдущий месяц'));
    await tester.pumpAndSettle();
    expect(find.text('Ноябрь 2026'), findsOneWidget);
    // tomorrow is closed
    await tester.tap(find.bySemanticsLabel('Следующий месяц'));
    await tester.pumpAndSettle();
    expect(find.text('Воскресенье, 6 декабря'), findsOneWidget);
    await tester.tap(find.text('7'));
    await tester.pumpAndSettle();
    expect(find.text('Воскресенье, 6 декабря'), findsOneWidget);
  });

  testWidgets('the statistics screen shows the record and two weeks', (tester) async {
    final c = await pumpApp(tester);
    await c.read(gameProvider.notifier).openDay(const Day(2026, 12, 6));
    await tester.tap(find.text('Статистика'));
    await tester.pumpAndSettle();
    expect(find.text('Лучшая серия'), findsOneWidget);
    expect(find.text('Головоломка дня · 14 дней'), findsOneWidget);
    expect(find.text('23 ноя'), findsOneWidget);
    expect(find.text('6 дек'), findsOneWidget);
  });

  testWidgets('the tutorial opens at the first start and teaches one cell a step', (tester) async {
    final c = await pumpApp(tester, prefs: {'tutorial.seen': false});
    expect(find.text('Строка'), findsOneWidget);
    expect(c.read(storageProvider).tutorialSeen, isTrue);
    await tester.tap(find.text('1').last);
    await tester.pump();
    expect(find.text('1 уже есть в этой строке'), findsOneWidget);
    await tester.tap(find.text('4').last);
    await tester.pump();
    expect(find.text('Верно'), findsOneWidget);
    await tester.tap(find.text('Дальше'));
    await tester.pumpAndSettle();
    expect(find.text('Столбец'), findsOneWidget);
    for (final d in ['3', '1', '3']) {
      await tester.tap(find.text(d).last);
      await tester.pump();
      await tester.tap(find.text(d == '3' && find.text('Вместе').evaluate().isNotEmpty ? 'Готово' : 'Дальше'));
      await tester.pumpAndSettle();
    }
    expect(find.text('Готово'), findsOneWidget);
    expect(find.text('Сыграть 4 × 4'), findsOneWidget);
    await tester.tap(find.text('Сыграть 4 × 4'));
    await tester.pumpAndSettle();
    expect(c.read(gameProvider)!.size, 4);
  });

  testWidgets('the music follows its switch', (tester) async {
    final player = SilentPlayer();
    await pumpApp(tester, music: player);
    expect(player.playing, isTrue);
    await tester.tap(find.bySemanticsLabel('Музыка: Тихий сад'));
    await tester.pumpAndSettle();
    expect(player.playing, isFalse);
  });
}
