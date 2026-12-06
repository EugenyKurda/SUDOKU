import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app.dart';
import '../l10n/strings.dart';
import '../state.dart';
import '../ui/icons.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import 'heading.dart';
import 'game_screen.dart';

/// The end of a countdown game: the outlined seal, "Time's up", the figures and
/// two ways on. A fact and a way out, no regrets.
class OverScreen extends ConsumerWidget {
  const OverScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final g = ref.watch(gameProvider);
    final settings = ref.watch(settingsProvider);
    final t = Strings.of(context);
    if (g == null) return const Screen(child: SizedBox.expand());
    void home() => Navigator.of(context).popUntil((r) => r.isFirst);
    return Screen(
      child: Column(
        children: [
          NavBar(
            leading: NavIcon(InkIcon.back, label: t.back, onTap: home),
            center: MusicToggle(on: settings.music, onTap: ref.read(settingsProvider.notifier).toggleMusic),
          ),
          const Spacer(),
          const Seal(size: 40, outline: true),
          const SizedBox(height: Tokens.space4),
          Semantics(
            header: true,
            label: '${t.gameOver}. ${t.timeUp}',
            excludeSemantics: true,
            child: InkText(t.timeUp, InkType.headingDisplay, color: (c) => c.sumi),
          ),
          const SizedBox(height: Tokens.space2),
          InkText(headingOf(g, t, ref.watch(todayProvider)).caption, InkType.uiLabel, color: (c) => c.usuzumi),
          const SizedBox(height: Tokens.space8),
          StatRow(items: [(t.limit, clockText(g.rules.limit * 60)), (t.filled, '${g.filled} / ${g.size * g.size}')]),
          const Spacer(),
          InkButton(
            t.startOver,
            onTap: () {
              ref.read(gameProvider.notifier).restart();
              Navigator.of(context).pushReplacement(fadeRoute((_) => const GameScreen()));
            },
          ),
          const SizedBox(height: Tokens.space3),
          InkButton(t.toHome, kind: ButtonKind.quiet, onTap: home),
          const SizedBox(height: Tokens.space6),
        ],
      ),
    );
  }
}
