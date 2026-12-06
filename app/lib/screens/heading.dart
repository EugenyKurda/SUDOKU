import '../daily/day.dart';
import '../game/game.dart';
import '../l10n/strings.dart';

/// A game's heading, read in the language of the moment: title, date line and caption.
/// Today's puzzle is "the daily puzzle"; an earlier day comes from the archive.
({String title, String sub, String caption}) headingOf(Game g, Strings t, Day today) {
  final d = Day.parse(g.day);
  if (d == null) return (title: t.newGame, sub: sizeLabel(g.size), caption: '${t.newGame} · ${sizeLabel(g.size)}');
  final date = t.dayMonth(d.day, d.month);
  return (title: t.daily, sub: date, caption: '${d == today ? t.daily : t.archive} · $date');
}
