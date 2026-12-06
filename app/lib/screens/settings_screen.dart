import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/storage.dart';
import '../l10n/strings.dart';
import '../state.dart';
import '../ui/icons.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';

/// Theme, music and language: the app's own choices, applied at once, in a game too.
/// Board, time and hints belong to a game and are chosen on the new game screen.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Strings.of(context);
    final s = ref.watch(settingsProvider);
    final set = ref.read(settingsProvider.notifier);

    Widget row(String label, Widget choice) => Padding(
      padding: const EdgeInsets.only(bottom: Tokens.space6),
      child: Column(
        children: [
          InkText(label, InkType.uiLabel, color: (c) => c.usuzumi),
          const SizedBox(height: Tokens.space2),
          choice,
        ],
      ),
    );

    return Screen(
      child: Column(
        children: [
          NavBar(
            leading: NavIcon(InkIcon.back, label: t.back, onTap: () => Navigator.of(context).pop()),
            center: MusicToggle(on: s.music, onTap: set.toggleMusic),
          ),
          const SizedBox(height: Tokens.space2),
          InkText(t.settings, InkType.uiTitle, color: (c) => c.sumi),
          const SizedBox(height: Tokens.space6),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  row(
                    t.theme,
                    Segmented<ThemeChoice>(
                      value: s.theme,
                      options: [
                        SegOption(ThemeChoice.paper, t.paper),
                        SegOption(ThemeChoice.lacquer, t.lacquer),
                        SegOption(ThemeChoice.auto, t.auto),
                      ],
                      onChanged: (v) => set.update(s.copyWith(theme: v)),
                    ),
                  ),
                  row(
                    t.music,
                    Segmented<bool>(
                      value: s.music,
                      options: [SegOption(true, t.musicTitle), SegOption(false, t.silence)],
                      onChanged: (v) => set.update(s.copyWith(music: v)),
                    ),
                  ),
                  row(
                    t.language,
                    Segmented<Lang>(
                      value: t.lang,
                      // each language is named in itself
                      options: [SegOption(Lang.ru, Strings.ru.langName), SegOption(Lang.en, Strings.en.langName)],
                      onChanged: (v) => set.update(s.copyWith(lang: () => v)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
