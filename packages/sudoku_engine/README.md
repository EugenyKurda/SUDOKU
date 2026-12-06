# sudoku_engine

Движок головоломок на чистом Dart: перенос `generator/sudoku.js` строка в строку, без зависимостей.

- `generate(size:, level:, seed:)` → `Puzzle` (`givens`, `solution`, `clues`, `techniques`, `seed`).
- `solve(size, givens)` — число решений (0, 1 или 2) и решение.
- `grade(size, givens)` — нужные приёмы.
- `canonical(size, givens)` — строка для отпечатка, от неё считается SHA-256.

Одно зерно даёт ту же головоломку, что и JS-версия, побайтно. Это проверяет `test/golden_test.dart` на всех 16 полях и 4 уровнях по эталону `test/golden.json`.

После правки `generator/sudoku.js` эталон пересобирается из корня репозитория:

```bash
node packages/sudoku_engine/tool/make_golden.js > packages/sudoku_engine/test/golden.json
dart test   # в packages/sudoku_engine
```
