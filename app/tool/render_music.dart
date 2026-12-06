// Renders «Тихий сад» to a WAV file and prints its levels:
//   dart run tool/render_music.dart [seconds] [out.wav]
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:sudoku/music/quiet_garden.dart';

void main(List<String> args) {
  final seconds = args.isNotEmpty ? int.parse(args[0]) : 300;
  const rate = 44100;
  final g = QuietGarden(sampleRate: rate);
  final sw = Stopwatch()..start();
  final pcm = g.render(seconds * rate);
  stdout.writeln('rendered ${seconds}s in ${sw.elapsedMilliseconds} ms');
  final m = measure(pcm, rate);
  stdout.writeln(m);
  if (args.length > 1) File(args[1]).writeAsBytesSync(wav(pcm, rate));
}

/// Levels after the four-second entry: 100 ms RMS windows in dBFS, sample peak, and the
/// largest rise from one window to the next.
({double median, double quietest, double peak, double maxRise}) measure(Float32List pcm, int rate) {
  final win = rate ~/ 10, start = 5 * rate;
  final levels = <double>[];
  var peak = 0.0;
  for (var f = start; f + win <= pcm.length ~/ 2; f += win) {
    var sum = 0.0;
    for (var i = f; i < f + win; i++) {
      final l = pcm[i * 2], r = pcm[i * 2 + 1];
      sum += (l * l + r * r) / 2;
      peak = math.max(peak, math.max(l.abs(), r.abs()));
    }
    levels.add(10 * math.log(sum / win + 1e-12) / math.ln10);
  }
  var rise = 0.0;
  for (var i = 1; i < levels.length; i++) {
    rise = math.max(rise, levels[i] - levels[i - 1]);
  }
  final sorted = [...levels]..sort();
  final q = levels.indexOf(sorted.first);
  stdout.writeln(
    "quietest at ${(5 + q / 10).toStringAsFixed(1)}s, 1st pct ${sorted[sorted.length ~/ 100].toStringAsFixed(1)}",
  );
  return (
    median: sorted[sorted.length ~/ 2],
    quietest: sorted.first,
    peak: 20 * math.log(peak) / math.ln10,
    maxRise: rise,
  );
}

Uint8List wav(Float32List pcm, int rate) {
  final n = pcm.length, b = ByteData(44 + n * 2);
  void s(int o, String t) {
    for (var i = 0; i < 4; i++) {
      b.setUint8(o + i, t.codeUnitAt(i));
    }
  }

  s(0, 'RIFF');
  b.setUint32(4, 36 + n * 2, Endian.little);
  s(8, 'WAVE');
  s(12, 'fmt ');
  b.setUint32(16, 16, Endian.little);
  b.setUint16(20, 1, Endian.little);
  b.setUint16(22, 2, Endian.little);
  b.setUint32(24, rate, Endian.little);
  b.setUint32(28, rate * 4, Endian.little);
  b.setUint16(32, 4, Endian.little);
  b.setUint16(34, 16, Endian.little);
  s(36, 'data');
  b.setUint32(40, n * 2, Endian.little);
  for (var i = 0; i < n; i++) {
    b.setInt16(44 + i * 2, (pcm[i].clamp(-1.0, 1.0) * 32767).round(), Endian.little);
  }
  return b.buffer.asUint8List();
}
