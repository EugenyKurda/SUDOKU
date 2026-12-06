import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app.dart';
import '../game/game.dart';
import '../l10n/strings.dart';
import '../state.dart';
import '../ui/board.dart';
import '../ui/controls.dart';
import '../ui/icons.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import 'game_screen.dart';

class Lesson {
  final String givens;
  final int target;
  final int answer;
  final BoardFocus focus;
  const Lesson(this.givens, this.target, this.answer, this.focus);
}

const lessonSolution = '1234341221434321';

/// Row, column, box, and all together: one cell a step. Titles and texts are in [Strings.lessons].
const lessons = [
  Lesson('1230000000000000', 3, 4, BoardFocus.row),
  Lesson('0200040001000000', 13, 3, BoardFocus.col),
  Lesson('0000000000430020', 15, 1, BoardFocus.box),
  Lesson('1000040200000000', 4, 3, BoardFocus.all),
];

/// Where [d] already stands next to [target]: 'row', 'col', 'box', or null.
String? clash(String givens, int target, int d) {
  final g = parseCells(givens);
  final r = target ~/ 4, c = target % 4;
  bool sameBox(int j) => (j ~/ 4) ~/ 2 == r ~/ 2 && (j % 4) ~/ 2 == c ~/ 2;
  for (final (kind, test) in [('row', (int j) => j ~/ 4 == r), ('col', (int j) => j % 4 == c), ('box', sameBox)]) {
    for (var j = 0; j < 16; j++) {
      if (j != target && g[j] == d && test(j)) return kind;
    }
  }
  return null;
}

/// Four steps on a 4 × 4 board. A wrong digit stands as it is, and the same digit
/// already in the row, column or box lights up; "Next" opens only after the right one.
class TutorialScreen extends ConsumerStatefulWidget {
  const TutorialScreen({super.key});

  @override
  ConsumerState<TutorialScreen> createState() => _TutorialScreenState();
}

class _TutorialScreenState extends ConsumerState<TutorialScreen> {
  int step = 0;
  int entry = 0;

  @override
  void initState() {
    super.initState();
    final storage = ref.read(storageProvider);
    if (!storage.tutorialSeen) storage.markTutorialSeen();
  }

  Future<void> _playSmall() async {
    final nav = Navigator.of(context);
    final rules = ref.read(choiceProvider).copyWith(size: 4, level: 1);
    await ref.read(gameProvider.notifier).startNew(rules);
    if (!mounted) return;
    nav.pushReplacement(fadeRoute((_) => const GameScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final t = Strings.of(context);
    final c = SudokuTheme.of(context);
    final settings = ref.watch(settingsProvider);
    final last = step >= lessons.length;

    final head = <Widget>[
      NavBar(
        leading: NavIcon(InkIcon.close, label: t.closeTutorial, onTap: () => Navigator.of(context).pop()),
        center: MusicToggle(on: settings.music, onTap: ref.read(settingsProvider.notifier).toggleMusic),
      ),
      const SizedBox(height: Tokens.space2),
      Semantics(
        label: last ? t.tutorialDone : t.stepOf(step + 1, lessons.length),
        excludeSemantics: true,
        child: LevelMarks(
          level: last ? lessons.length : step + 1,
          count: lessons.length,
          mark: 8,
          on: c.sumi,
          off: c.sen,
        ),
      ),
      const SizedBox(height: Tokens.space2),
    ];

    Widget text(String s) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: Tokens.space6),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: boardWidth, minHeight: 44),
        child: InkText(s, InkType.uiBody, color: (c) => c.enpitsu),
      ),
    );

    final List<Widget> body;
    if (last) {
      body = [
        Semantics(header: true, child: InkText(t.done, InkType.uiTitle, color: (c) => c.sumi)),
        const SizedBox(height: Tokens.space2),
        text(t.rule),
        const SizedBox(height: Tokens.space6),
        Semantics(
          label: t.solvedLesson,
          child: BoardView(
            data: BoardData(size: 4, givens: parseCells(lessonSolution), entries: List.filled(16, 0)),
            highlight: false,
          ),
        ),
        const Spacer(),
        const SizedBox(height: Tokens.space6),
        InkButton(t.playSmall, onTap: _playSmall),
        const SizedBox(height: Tokens.space3),
        InkButton(t.toHome, kind: ButtonKind.quiet, onTap: () => Navigator.of(context).pop()),
      ];
    } else {
      final l = lessons[step];
      final (title, about) = t.lessons[step];
      final ok = entry == l.answer, wrong = entry != 0 && !ok;
      final where = wrong ? clash(l.givens, l.target, entry) : null;
      final msg = ok
          ? t.correct
          : wrong
          ? (where != null ? t.already(entry, t.where[where]!) : t.noFit)
          : '';
      body = [
        Semantics(header: true, child: InkText(title, InkType.uiTitle, color: (c) => c.sumi)),
        const SizedBox(height: Tokens.space2),
        text(about),
        const SizedBox(height: Tokens.space6),
        Semantics(
          label: t.lessonBoard,
          child: BoardView(
            data: BoardData(
              size: 4,
              givens: parseCells(l.givens),
              entries: [for (var i = 0; i < 16; i++) i == l.target ? entry : 0],
              selected: l.target,
            ),
            focus: l.focus,
          ),
        ),
        const SizedBox(height: Tokens.space4),
        Semantics(
          liveRegion: true,
          child: SizedBox(height: 14, child: InkText(msg, InkType.uiLabel, color: (c) => ok ? c.sumi : c.usuzumi)),
        ),
        const Spacer(),
        const SizedBox(height: Tokens.space6),
        NumberPad(
          size: 4,
          done: const {},
          active: entry == 0 ? null : entry,
          onInput: ok ? null : (d) => setState(() => entry = d),
        ),
        const SizedBox(height: Tokens.space4),
        InkButton(
          step + 1 < lessons.length ? t.next : t.done,
          onTap: ok
              ? () => setState(() {
                  step++;
                  entry = 0;
                })
              : null,
        ),
      ];
    }

    return Screen(
      child: LayoutBuilder(
        builder: (context, box) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: box.maxHeight),
            child: IntrinsicHeight(
              child: Column(
                children: [
                  ...head,
                  ...body,
                  const SizedBox(height: Tokens.space6),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
