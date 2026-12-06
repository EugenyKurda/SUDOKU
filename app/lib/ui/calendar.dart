// The calendar parts of the design system: the day's page (DayCard), the month
// on the board's lines (MonthGrid) and the daily puzzle's time by day (TimeChart).
import 'package:flutter/widgets.dart';

import '../daily/day.dart';
import '../data/stats.dart';
import '../l10n/strings.dart';
import 'theme.dart';
import 'widgets.dart';

/// The daily puzzle as a tear-off calendar page: month, the big number, weekday, season.
/// A double frame like the board's: the page and the board read as pages of one book.
class DayCard extends StatelessWidget {
  final Day day;
  final String season;
  const DayCard({super.key, required this.day, required this.season});

  @override
  Widget build(BuildContext context) {
    final c = SudokuTheme.of(context);
    final t = Strings.of(context);
    return Semantics(
      container: true,
      label: '${t.daily}. ${t.weekdays[day.weekday]}, ${t.dayMonth(day.day, day.month)}. $season',
      excludeSemantics: true,
      child: Container(
        width: boardWidth + 10,
        padding: const EdgeInsets.all(5 - Tokens.strokeCell),
        decoration: BoxDecoration(
          border: Border.all(color: c.sumi, width: Tokens.strokeCell),
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: Tokens.space6, horizontal: Tokens.space4),
          decoration: BoxDecoration(
            color: c.kamiBan,
            border: Border.all(color: c.sumi, width: Tokens.strokeBox),
          ),
          child: Column(
            children: [
              Text(t.months[day.month - 1], style: inkStyle(InkType.uiLabel, c.usuzumi)),
              const SizedBox(height: Tokens.space1),
              Text('${day.day}', style: inkStyle(InkType.dayDisplay, c.sumi, tabular: true)),
              const SizedBox(height: Tokens.space1),
              Text(t.weekdays[day.weekday], style: inkStyle(InkType.uiLabel, c.usuzumi)),
              const SizedBox(height: Tokens.space6),
              Text(season, textAlign: TextAlign.center, style: inkStyle(InkType.uiBody, c.usuzumi)),
            ],
          ),
        ),
      ),
    );
  }
}

/// The month on the board's lines: square days, weeks from Monday, a day's state told
/// by tone and mark, not by colour. Future days and days before the archive are closed.
class MonthGrid extends StatelessWidget {
  final int year, month; // month 1–12
  final DayState Function(int day) stateOf;
  final int? today;
  final int? selected;
  final ValueChanged<int> onSelect;
  const MonthGrid({
    super.key,
    required this.year,
    required this.month,
    required this.stateOf,
    required this.onSelect,
    this.today,
    this.selected,
  });

  @override
  Widget build(BuildContext context) {
    final c = SudokuTheme.of(context);
    final t = Strings.of(context);
    final total = Day.daysInMonth(year, month), lead = Day(year, month, 1).weekday;
    final rows = ((lead + total) / 7).ceil();
    const side = boardWidth / 7;

    Widget dayCell(int d) {
      final state = stateOf(d);
      final closed = state == DayState.future || state == DayState.closed;
      final isSel = selected == d, isToday = today == d;
      final stateWord = t.dayStates[state.name];
      return Pressable(
        onTap: closed ? null : () => onSelect(d),
        selected: isSel,
        label: [t.dayMonth(d, month), ?stateWord, if (isToday) t.today].join(', '),
        builder: (context, pressed) {
          final bg = isSel
              ? c.sumi
              : state == DayState.solved
              ? c.kage
              : pressed
              ? c.kasumi
              : const Color(0x00000000);
          final fg = isSel
              ? c.onSumi
              : closed
              ? c.sen
              : state == DayState.missed
              ? c.usuzumi
              : c.sumi;
          return AnimatedContainer(
            duration: inkFade,
            curve: inkCurve,
            width: side,
            height: side,
            color: bg,
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (isToday)
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: c.sumi, width: Tokens.strokeBox),
                      ),
                      padding: const EdgeInsets.all(3 - Tokens.strokeBox),
                      child: isSel
                          ? Container(
                              decoration: BoxDecoration(
                                border: Border.all(color: c.onSumi, width: 3 - Tokens.strokeBox),
                              ),
                            )
                          : null,
                    ),
                  ),
                Text('$d', style: inkStyle(InkType.uiBody, fg, tabular: true)),
                if (state == DayState.progress) Positioned(bottom: 6, child: Container(width: 6, height: 6, color: fg)),
              ],
            ),
          );
        },
      );
    }

    Widget legendKey(Widget box, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        box,
        const SizedBox(width: Tokens.space2),
        Text(label, style: inkStyle(InkType.uiLabel, c.usuzumi)),
      ],
    );

    return SizedBox(
      width: boardWidth,
      child: Column(
        children: [
          ExcludeSemantics(
            child: Row(
              children: [
                for (final w in t.weekShort)
                  Expanded(
                    child: Text(w, textAlign: TextAlign.center, style: inkStyle(InkType.uiLabel, c.usuzumi)),
                  ),
              ],
            ),
          ),
          const SizedBox(height: Tokens.space2),
          Semantics(
            container: true,
            label: '${t.months[month - 1]} $year',
            child: Stack(
              children: [
                Container(
                  color: c.kamiBan,
                  child: Column(
                    children: [
                      for (var r = 0; r < rows; r++)
                        Row(
                          children: [
                            for (var k = 0; k < 7; k++)
                              () {
                                final d = r * 7 + k - lead + 1;
                                return d < 1 || d > total ? const SizedBox.square(dimension: side) : dayCell(d);
                              }(),
                          ],
                        ),
                    ],
                  ),
                ),
                Positioned.fill(
                  child: IgnorePointer(child: CustomPaint(painter: _GridLines(c, 7, rows))),
                ),
              ],
            ),
          ),
          const SizedBox(height: Tokens.space4),
          ExcludeSemantics(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                legendKey(Container(width: 12, height: 12, color: c.kage), t.solved),
                const SizedBox(width: Tokens.space6),
                legendKey(
                  Container(
                    width: 12,
                    height: 12,
                    padding: const EdgeInsets.all(3 - Tokens.strokeCell),
                    decoration: BoxDecoration(
                      color: c.kamiBan,
                      border: Border.all(color: c.sen, width: Tokens.strokeCell),
                    ),
                    child: Container(color: c.sumi),
                  ),
                  t.started,
                ),
                const SizedBox(width: Tokens.space6),
                legendKey(
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: c.kamiBan,
                      border: Border.all(color: c.sumi, width: Tokens.strokeBox),
                    ),
                  ),
                  t.todayLabel,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GridLines extends CustomPainter {
  final InkColors c;
  final int cols, rows;
  _GridLines(this.c, this.cols, this.rows);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width / cols, h = size.height / rows;
    final thin = Paint()
      ..color = c.sen
      ..strokeWidth = Tokens.strokeCell;
    for (var x = 1; x < cols; x++) {
      canvas.drawLine(Offset(x * w, 0), Offset(x * w, size.height), thin);
    }
    for (var y = 1; y < rows; y++) {
      canvas.drawLine(Offset(0, y * h), Offset(size.width, y * h), thin);
    }
    canvas.drawRect(
      Rect.fromLTWH(0.75, 0.75, size.width - 1.5, size.height - 1.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..color = c.sumi
        ..strokeWidth = Tokens.strokeBox,
    );
  }

  @override
  bool shouldRepaint(_GridLines old) => old.c != c || old.rows != rows;
}

/// One day on the chart.
class ChartDay {
  final String label;
  final DayState state;
  final int? seconds;
  const ChartDay(this.label, this.state, this.seconds);
}

/// The daily puzzle's time by day: one row of straight bars on a quiet base line and a
/// dotted average. A tap on a column writes its day in the caption.
class TimeChart extends StatefulWidget {
  final List<ChartDay> days;
  final String caption;
  final double height;
  const TimeChart({super.key, required this.days, required this.caption, this.height = 120});

  @override
  State<TimeChart> createState() => _TimeChartState();
}

class _TimeChartState extends State<TimeChart> {
  int _on = -1;

  String _dayText(ChartDay d, Strings t) => switch (d.state) {
    DayState.solved => '${d.label} · ${clockText(d.seconds ?? 0)}',
    DayState.progress => '${d.label} · ${clockText(d.seconds ?? 0)}, ${t.dayStates['progress']}',
    _ => '${d.label} · ${t.dayStates['missed']}',
  };

  void _pick(Offset p) {
    final n = widget.days.length;
    if (n == 0) return;
    final i = (p.dx / (boardWidth / n)).floor().clamp(0, n - 1);
    setState(() => _on = _on == i ? -1 : i);
  }

  @override
  Widget build(BuildContext context) {
    final c = SudokuTheme.of(context);
    final t = Strings.of(context);
    final days = widget.days;
    final solved = [
      for (final d in days)
        if (d.state == DayState.solved && d.seconds != null) d.seconds!,
    ];
    final avg = solved.isEmpty ? 0 : solved.reduce((a, b) => a + b) / solved.length;
    final live = _on >= 0 && _on < days.length;
    return SizedBox(
      width: boardWidth,
      child: Column(
        children: [
          Semantics(
            liveRegion: true,
            child: Text(
              live ? _dayText(days[_on], t) : widget.caption,
              style: inkStyle(InkType.uiLabel, live ? c.sumi : c.usuzumi),
            ),
          ),
          const SizedBox(height: Tokens.space3),
          Semantics(
            label: [widget.caption, for (final d in days) _dayText(d, t)].join('. '),
            excludeSemantics: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (d) => _pick(d.localPosition),
              child: CustomPaint(
                size: Size(boardWidth, widget.height),
                painter: _ChartPainter(c, days, avg.toDouble(), _on),
              ),
            ),
          ),
          const SizedBox(height: Tokens.space3),
          ExcludeSemantics(
            child: Row(
              children: [
                Expanded(
                  child: Text(days.isEmpty ? '' : days.first.label, style: inkStyle(InkType.uiLabel, c.usuzumi)),
                ),
                Text(avg > 0 ? t.averageLine(clockText(avg.round())) : '', style: inkStyle(InkType.uiLabel, c.usuzumi)),
                Expanded(
                  child: Text(
                    days.isEmpty ? '' : days.last.label,
                    textAlign: TextAlign.right,
                    style: inkStyle(InkType.uiLabel, c.usuzumi),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChartPainter extends CustomPainter {
  final InkColors c;
  final List<ChartDay> days;
  final double avg;
  final int on;
  _ChartPainter(this.c, this.days, this.avg, this.on);

  @override
  void paint(Canvas canvas, Size size) {
    const top = 8.0;
    final w = size.width, h = size.height, count = days.isEmpty ? 1 : days.length;
    var max = 60.0;
    for (final d in days) {
      if (d.seconds != null && d.state != DayState.missed && d.seconds! > max) max = d.seconds!.toDouble();
    }
    double y(num s) => h - (s / max) * (h - top);
    final pitch = w / count, bw = (pitch - 6).clamp(4.0, 12.0);
    final ink = Paint()..color = c.sumi;
    for (var i = 0; i < days.length; i++) {
      final d = days[i], x = i * pitch + (pitch - bw) / 2;
      if (i == on) canvas.drawRect(Rect.fromLTWH(i * pitch, 0, pitch, h), Paint()..color = c.kasumi);
      if (d.state == DayState.progress && d.seconds != null) {
        final t = y(d.seconds!).clamp(0.0, h - 2);
        canvas.drawRect(
          Rect.fromLTWH(x + 0.5, t + 0.5, bw - 1, h - t - 1),
          Paint()
            ..style = PaintingStyle.stroke
            ..color = c.sumi
            ..strokeWidth = Tokens.strokeCell,
        );
      } else if (d.state == DayState.solved && d.seconds != null) {
        canvas.drawRect(Rect.fromLTWH(x, y(d.seconds!), bw, h - y(d.seconds!)), ink);
      } else {
        canvas.drawRect(Rect.fromLTWH(x, h - 3, bw, 1.5), Paint()..color = c.sen);
      }
    }
    canvas.drawLine(
      Offset(0, h - 0.5),
      Offset(w, h - 0.5),
      Paint()
        ..color = c.sen
        ..strokeWidth = Tokens.strokeCell,
    );
    if (avg > 0) {
      final ay = y(avg).roundToDouble() + 0.5;
      final dash = Paint()
        ..color = c.usuzumi
        ..strokeWidth = Tokens.strokeCell;
      for (var x = 0.0; x < w; x += 5) {
        canvas.drawLine(Offset(x, ay), Offset((x + 2).clamp(0, w), ay), dash);
      }
    }
  }

  @override
  bool shouldRepaint(_ChartPainter old) => true;
}
