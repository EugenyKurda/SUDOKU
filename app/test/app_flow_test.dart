import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sudoku/app.dart';
import 'package:sudoku/data/storage.dart';
import 'package:sudoku/game/puzzle_source.dart';
import 'package:sudoku/state.dart';
import 'package:sudoku/ui/board.dart';
import 'package:sudoku_engine/sudoku_engine.dart' as engine;

final puzzle = engine.generate(size: 9, level: 1, seed: '0123456789abcdef0123456789abcdef');

Future<ProviderContainer> pumpApp(WidgetTester tester, {Map<String, Object> prefs = const {}}) async {
  SharedPreferences.setMockInitialValues({'settings.lang': 'ru', ...prefs});
  final storage = await Storage.open();
  tester.view.physicalSize = const Size(390, 844) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: [
      storageProvider.overrideWithValue(storage),
      puzzleSourceProvider.overrideWithValue(
        PuzzleSource(
          history: storage.readHistory,
          remember: storage.addToHistory,
          generate: (size, level) async => puzzle,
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

    await tester.tap(find.text('Новая игра').first);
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

  testWidgets('a game in progress is offered on the home screen', (tester) async {
    final container = await pumpApp(tester);
    await container.read(gameProvider.notifier).startNew(container.read(choiceProvider));
    await tester.pumpAndSettle();
    expect(find.textContaining('Продолжить'), findsOneWidget);
    expect(deviceLang(), isNotNull);
  });
}
