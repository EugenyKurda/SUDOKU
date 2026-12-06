import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:sudoku/music/quiet_garden.dart';

void main() {
  // the design system's measure: two minutes at the default level, 100 ms windows after the entry
  test('«Тихий сад» swells and fades without a strike', () {
    const rate = 22050;
    final g = QuietGarden(sampleRate: rate);
    final pcm = g.render(150 * rate);
    const win = rate ~/ 10, start = 5 * rate;
    final levels = <double>[];
    var peak = 0.0;
    for (var f = start; f + win <= pcm.length ~/ 2; f += win) {
      var sum = 0.0;
      for (var i = f; i < f + win; i++) {
        final l = pcm[i * 2], r = pcm[i * 2 + 1];
        expect(l.isFinite && r.isFinite, isTrue);
        sum += (l * l + r * r) / 2;
        peak = math.max(peak, math.max(l.abs(), r.abs()));
      }
      levels.add(10 * math.log(sum / win) / math.ln10);
    }
    var rise = 0.0;
    for (var i = 1; i < levels.length; i++) {
      rise = math.max(rise, levels[i] - levels[i - 1]);
    }
    final sorted = [...levels]..sort();
    final median = sorted[sorted.length ~/ 2];
    expect(rise, lessThan(3), reason: 'never louder by 3 dB in 100 ms');
    expect(20 * math.log(peak) / math.ln10, lessThan(-11), reason: 'peaks under −11 dBFS');
    expect(median, inInclusiveRange(-27, -23), reason: 'median near −25 dBFS');
    expect(sorted[sorted.length ~/ 100], greaterThan(-30), reason: 'quiet places not much under −29 dBFS');
  });

  test('the piece opens the same way each time, and every voice keeps to the scale', () {
    final a = QuietGarden(sampleRate: 8000), b = QuietGarden(sampleRate: 8000);
    a.render(8000 * 120);
    b.render(8000 * 120);
    final ea = a.takeEvents(), eb = b.takeEvents();
    expect(ea.map((e) => '${e.time}'), eb.map((e) => '${e.time}'));
    final tones = ea.whereType<ToneEvent>().toList();
    expect(tones.length, greaterThan(15));
    expect(tones.every((t) => t.step >= 3 && t.step <= 14), isTrue);
    expect(ea.whereType<ChordEvent>().map((c) => c.root).take(3), [0, 2, 1]);
  });
}
