import 'package:flutter/widgets.dart';

import 'theme.dart';

/// The app's own icon set, the same path data as `Icon` in the design system:
/// a 24px grid, stroke-icon lines, square caps and mitred corners.
enum InkIcon {
  back('M14.5 5 7.5 12l7 7'),
  forward('M9.5 5l7 7-7 7'),
  pause('M9 6v12M15 6v12'),
  play('M8.5 6v12l9.5-6z'),
  undo('M8.5 5.5 4.5 9.5l4 4M4.5 9.5H16V18H9'),
  erase('M9.5 19.5 4 14l9-9 7 7-7.5 7.5M8.5 9.5l7 7M9.5 19.5H20'),
  pencil('M4.5 19.5 5.3 15.6 15.6 5.3 18.7 8.4 8.4 18.7zM13.5 7.4l3.1 3.1M5.3 15.6l3.1 3.1'),
  hint(
    'M10.5 10.5h3v3h-3zM12 3.5v4M12 16.5v4M3.5 12h4M16.5 12h4M6 6l2.8 2.8M15.2 15.2 18 18M18 6l-2.8 2.8M8.8 15.2 6 18',
  ),
  share('M12 15V4M7.5 8.5 12 4l4.5 4.5M5 12.5V20h14v-7.5'),
  close('M6 6l12 12M18 6 6 18'),
  calendar('M4.5 6.5h15v13h-15zM4.5 10.5h15M8.5 4v4M15.5 4v4M10.5 13.5h3v3h-3z'),
  sliders('M4 7h4M12 7h8M8 5h4v4H8zM4 12h10M18 12h2M14 10h4v4h-4zM4 17h4M12 17h8M8 15h4v4H8z'),
  loupe('M4 9V4h5M15 4h5v5M20 15v5h-5M9 20H4v-5M10.5 10.5h3v3h-3z'),
  sound('M4.5 9.5H8l4.5-4v13L8 14.5H4.5zM16 9.5v5M19 7.5v9'),
  mute('M4.5 9.5H8l4.5-4v13L8 14.5H4.5zM15.5 9.5l5 5M20.5 9.5l-5 5');

  final String d;
  const InkIcon(this.d);

  static final Map<InkIcon, Path> _paths = {};
  Path get path => _paths[this] ??= parseSvgPath(d);
}

/// Parses the small SVG path subset the icon set uses: M L H V Z, absolute and relative.
Path parseSvgPath(String d) {
  final path = Path();
  final tokens = RegExp(r'[MmLlHhVvZz]|-?\d*\.?\d+').allMatches(d).map((m) => m.group(0)!).toList();
  var i = 0;
  var cmd = 'M';
  double x = 0, y = 0, sx = 0, sy = 0;
  bool isCmd(String t) => RegExp(r'^[A-Za-z]$').hasMatch(t);
  double num() => double.parse(tokens[i++]);
  while (i < tokens.length) {
    if (isCmd(tokens[i])) cmd = tokens[i++];
    switch (cmd) {
      case 'M' || 'm':
        final nx = num(), ny = num();
        x = cmd == 'm' ? x + nx : nx;
        y = cmd == 'm' ? y + ny : ny;
        sx = x;
        sy = y;
        path.moveTo(x, y);
        cmd = cmd == 'm' ? 'l' : 'L'; // following pairs are line-tos
      case 'L' || 'l':
        final nx = num(), ny = num();
        x = cmd == 'l' ? x + nx : nx;
        y = cmd == 'l' ? y + ny : ny;
        path.lineTo(x, y);
      case 'H' || 'h':
        final nx = num();
        x = cmd == 'h' ? x + nx : nx;
        path.lineTo(x, y);
      case 'V' || 'v':
        final ny = num();
        y = cmd == 'v' ? y + ny : ny;
        path.lineTo(x, y);
      case 'Z' || 'z':
        path.close();
        x = sx;
        y = sy;
    }
  }
  return path;
}

class InkIconView extends StatelessWidget {
  final InkIcon icon;
  final Color? color;
  final double size;
  const InkIconView(this.icon, {super.key, this.color, this.size = 24});

  @override
  Widget build(BuildContext context) {
    final c = color ?? DefaultTextStyle.of(context).style.color ?? SudokuTheme.of(context).sumi;
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _IconPainter(icon, c)),
    );
  }
}

class _IconPainter extends CustomPainter {
  final InkIcon icon;
  final Color color;
  _IconPainter(this.icon, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    canvas.drawPath(
      icon.path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = Tokens.strokeIcon
        ..strokeCap = StrokeCap.square
        ..strokeJoin = StrokeJoin.miter
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_IconPainter old) => old.icon != icon || old.color != color;
}
