// «Тихий сад» — the app's one piece of music, rendered sample by sample on the
// phone: no files, no network, no recordings. A port of `Music` from the design
// system (design-system/components/bundle.js), which plays it with Web Audio.
//
// Nothing in it strikes, plucks or keeps a beat: every tone swells in over 3.2 s
// and fades over 6.5 s, brightening as it grows. A drone on open fifths drifts
// ре → соль → ми → ля, 56 s on each chord, crossfading over 16 s. Above it five
// voices repeat on their own periods (19 to 41 s, ±6 %), so the tones meet in a
// new order every time and never line up into a pulse. Yo pentatonic on ре,
// three octaves. One seed, so the piece opens the same way each time.
//
// Web Audio's convolver and compressor are replaced by a small Freeverb-style
// room and a slow compressor; the levels are calibrated in the test.
import 'dart:math' as math;
import 'dart:typed_data';

const double _sectionLen = 56, _fade = 16, _attack = 3.2, _release = 6.5, _tone = 0.03;

/// Steps 0–14: ре ми соль ля си of the small, first and second octaves.
const List<double> musicSteps = [
  146.83, 164.81, 196, 220, 246.94, 293.66, 329.63, 392, 440, 493.88, 587.33, 659.26, 783.99, 880, 987.77, //
];

/// The drone's root (great octave) and the degrees (0 ре … 4 си) the voices lean on over it.
const List<({int degree, double hz, List<int> tones})> _roots = [
  (degree: 0, hz: 73.42, tones: [0, 1, 3]),
  (degree: 2, hz: 98, tones: [0, 2, 4]),
  (degree: 1, hz: 82.41, tones: [1, 2, 4]),
  (degree: 3, hz: 110, tones: [1, 3, 4]),
];

/// Five voices: lowest and highest step, period and first entry in seconds, pan, level.
const List<({int lo, int hi, double period, double at, double pan, double level})> _voices = [
  (lo: 3, hi: 7, period: 31.7, at: 9, pan: 0, level: 1),
  (lo: 5, hi: 9, period: 23.3, at: 1.5, pan: -0.35, level: 0.9),
  (lo: 7, hi: 11, period: 19.1, at: 5, pan: 0.3, level: 0.75),
  (lo: 9, hi: 13, period: 29.3, at: 14, pan: -0.15, level: 0.6),
  (lo: 10, hi: 14, period: 41.3, at: 21, pan: 0.45, level: 0.45),
];

/// Drone partials: ratio to the root, triangle or sine, level. The upper octave a hair flat.
const List<(double, bool, double)> _drone = [(1, false, 0.6), (1.5, false, 0.5), (2, true, 0.4), (1.9988, false, 0.25)];

/// What the piece did, for the picture or a test: a tone came in, or the chord changed.
sealed class MusicEvent {
  final double time;
  const MusicEvent(this.time);
}

class ToneEvent extends MusicEvent {
  final int step;
  final double dur;
  const ToneEvent(super.time, this.step, this.dur);
}

class ChordEvent extends MusicEvent {
  final int root;
  const ChordEvent(super.time, this.root);
}

/// mulberry32, as in the design system, so the voices choose the same way.
class _Rng {
  int _s;
  _Rng(int seed) : _s = seed & 0xFFFFFFFF;

  static int _imul(int a, int b) => (a * b) & 0xFFFFFFFF;

  double call() {
    _s = (_s + 0x6D2B79F5) & 0xFFFFFFFF;
    var t = _imul(_s ^ (_s >> 15), 1 | _s);
    t = ((t + _imul(t ^ (t >> 7), 61 | t)) & 0xFFFFFFFF) ^ t;
    return ((t ^ (t >> 14)) & 0xFFFFFFFF) / 4294967296;
  }
}

class _Voice {
  final int lo, hi;
  final double period, pan, level;
  double next;
  int last;
  _Voice(this.lo, this.hi, this.period, this.pan, this.level, this.next) : last = ((lo + hi) / 2).round();
}

class _ToneNote {
  final double start, hold, level, gl, gr;
  final double end;
  // phasor of the tone: cos and sin of the phase, turned by (wc, ws) each sample
  double c = 1, s = 0;
  final double wc, ws;
  _ToneNote(this.start, this.hold, this.level, double pan, double hz, int rate)
    : end = start + _attack + hold + _release,
      gl = math.cos((pan + 1) / 2 * math.pi / 2),
      gr = math.sin((pan + 1) / 2 * math.pi / 2),
      wc = math.cos(2 * math.pi * hz / rate),
      ws = math.sin(2 * math.pi * hz / rate);

  double env(double t) {
    final x = t - start;
    if (x <= 0) return 0;
    if (x < _attack) return level * math.pow(math.sin(x / _attack * math.pi / 2), 2);
    if (x < _attack + hold) return level;
    final y = (x - _attack - hold) / _release;
    if (y >= 1) return 0;
    return level * math.pow(math.cos(y * math.pi / 2), 2);
  }

  /// The octave above blooms in late and leaves early.
  double bloom(double t) {
    final a = start + _attack * 0.5, b = start + _attack + hold * 0.5, e = start + _attack + hold + _release * 0.4;
    if (t <= a || t >= e) return 0;
    if (t < b) return 0.14 * (t - a) / (b - a);
    return 0.14 * (e - t) / (e - b);
  }
}

class _DroneNote {
  final double hz, from, to;
  final List<double> phase = List.filled(_drone.length, 0);
  // the low-pass filter's state
  double x1 = 0, x2 = 0, y1 = 0, y2 = 0;
  double b0 = 0, b1 = 0, b2 = 0, a1 = 0, a2 = 0;
  _DroneNote(this.hz, this.from, this.to);

  double gain(double t) {
    if (t <= from || t >= to) return 0;
    final inLen = math.min(_fade, (to - from) / 2);
    var g = 1.0;
    if (t < from + inLen) g = math.sin((t - from) / inLen * math.pi / 2);
    if (t > to - _fade) g = math.min(g, math.cos((t - (to - _fade)) / _fade * math.pi / 2));
    // breathing on two periods that never meet
    final b = 1 + 0.1 * math.sin(2 * math.pi * (t - from) / 13) + 0.08 * math.sin(2 * math.pi * (t - from) / 19.7);
    return 0.032 * g * b;
  }

  /// The filter opens from 380 to 700 Hz and back over the chord.
  void tune(double t, int rate) {
    final mid = (from + to) / 2;
    final f = t < mid
        ? 380 + 320 * ((t - from) / (mid - from)).clamp(0, 1)
        : 700 - 320 * ((t - mid) / (to - mid)).clamp(0, 1);
    final w = 2 * math.pi * f / rate, cw = math.cos(w), alpha = math.sin(w) / (2 * math.sqrt1_2);
    final a0 = 1 + alpha;
    b0 = (1 - cw) / 2 / a0;
    b1 = (1 - cw) / a0;
    b2 = b0;
    a1 = -2 * cw / a0;
    a2 = (1 - alpha) / a0;
  }
}

class _Comb {
  final Float64List buf;
  int i = 0;
  double store = 0;
  final double feedback, damp;
  _Comb(int len, this.feedback, this.damp) : buf = Float64List(len);

  double process(double x) {
    final y = buf[i];
    store = y * (1 - damp) + store * damp;
    buf[i] = x + store * feedback;
    if (++i >= buf.length) i = 0;
    return y;
  }
}

class _Allpass {
  final Float64List buf;
  int i = 0;
  _Allpass(int len) : buf = Float64List(len);

  double process(double x) {
    final b = buf[i];
    final y = -x + b;
    buf[i] = x + b * 0.5;
    if (++i >= buf.length) i = 0;
    return y;
  }
}

/// A dark room, about 3.5 s to silence, entering after 30 ms.
class _Room {
  final List<_Comb> l, r;
  final List<_Allpass> al, ar;
  final Float64List pre;
  int pi = 0;
  _Room(int rate)
    : l = [for (final n in _combs) _comb(n, rate, 0)],
      r = [for (final n in _combs) _comb(n, rate, 23)],
      al = [for (final n in _allpasses) _Allpass((n * rate / 44100).round())],
      ar = [for (final n in _allpasses) _Allpass(((n + 23) * rate / 44100).round())],
      pre = Float64List((0.03 * rate).round());

  static const _combs = [1116, 1188, 1277, 1356, 1422, 1491, 1557, 1617];
  static const _allpasses = [556, 441, 341, 225];

  static _Comb _comb(int n, int rate, int spread) {
    final len = ((n + spread) * rate / 44100).round();
    return _Comb(len, math.pow(10, -3 * len / rate / 3.5).toDouble(), 0.45);
  }

  (double, double) process(double x) {
    final d = pre[pi];
    pre[pi] = x;
    if (++pi >= pre.length) pi = 0;
    var ol = 0.0, or = 0.0;
    for (final c in l) {
      ol += c.process(d);
    }
    for (final c in r) {
      or += c.process(d);
    }
    for (final a in al) {
      ol = a.process(ol);
    }
    for (final a in ar) {
      or = a.process(or);
    }
    return (ol, or);
  }
}

/// The piece itself. [render] gives the next stretch of sound, stereo, interleaved.
class QuietGarden {
  final int sampleRate;

  /// The listener's level, 0–1; 0.7 by default, as in the design system.
  final double volume;
  final _Rng _r;
  final double _t0 = 0.12;
  int _chord = 0;
  double _nextSection;
  final List<_Voice> _voiceState;
  final List<_ToneNote> _tones = [];
  final List<_DroneNote> _drones = [];
  final _Room _room;
  int _frame = 0;
  double _envDb = -120;

  /// Events scored but not yet taken by [takeEvents].
  final List<MusicEvent> _events = [];

  /// Calibrated so that at volume 0.7 the median sits near −25 dBFS (see the test).
  static const double trim = 1.3;

  QuietGarden({this.sampleRate = 44100, this.volume = 0.7, int seed = 2026})
    : _r = _Rng(seed),
      _nextSection = 0.12,
      _voiceState = [for (final v in _voices) _Voice(v.lo, v.hi, v.period, v.pan, v.level, 0.12 + v.at)],
      _room = _Room(sampleRate);

  /// Seconds rendered so far.
  double get time => _frame / sampleRate;

  List<MusicEvent> takeEvents() {
    final out = List.of(_events);
    _events.clear();
    return out;
  }

  ({int degree, double hz, List<int> tones}) _rootAt(double t) {
    final k = ((t - _t0) / _sectionLen).floor();
    return _roots[((k % 4) + 4) % 4];
  }

  int _nearestTone(List<int> tones, int from, int lo, int hi) {
    var best = lo;
    var bd = 99.0;
    for (var st = lo; st <= hi; st++) {
      if (!tones.contains(st % 5)) continue;
      final d = (st - from).abs() + _r() * 0.6;
      if (d < bd) {
        bd = d;
        best = st;
      }
    }
    return best;
  }

  void _scoreUntil(double horizon) {
    while (_nextSection < horizon + _fade) {
      final t = _nextSection, root = _roots[_chord % 4];
      _drones.add(_DroneNote(root.hz, math.max(_t0, t - _fade / 2), t + _sectionLen + _fade / 2));
      _events.add(ChordEvent(t, root.degree));
      _chord++;
      _nextSection = t + _sectionLen;
    }
    for (final v in _voiceState) {
      while (v.next < horizon) {
        final t = v.next;
        final move = _r() < 0.4 ? 0 : (_r() < 0.5 ? -1 : 1) * (_r() < 0.75 ? 1 : 2);
        final step = _nearestTone(_rootAt(t + _attack).tones, v.last + move, v.lo, v.hi);
        final hold = 1.5 + _r() * 3;
        _tones.add(_ToneNote(t, hold, _tone * v.level, v.pan, musicSteps[step], sampleRate));
        _events.add(ToneEvent(t, step, _attack + hold));
        v.last = step;
        v.next = t + v.period * (0.94 + _r() * 0.12);
      }
    }
  }

  /// The next [frames] frames: left and right, interleaved, within ±1.
  Float32List render(int frames) {
    final out = Float32List(frames * 2);
    const block = 128;
    final rate = sampleRate.toDouble();
    // the slow compressor: threshold −22 dB, knee 12, ratio 2.5, attack 50 ms, release 1.2 s
    final att = math.exp(-block / (0.05 * rate)), rel = math.exp(-block / (1.2 * rate));
    for (var b0 = 0; b0 < frames; b0 += block) {
      final n = math.min(block, frames - b0);
      final tA = (_frame + b0) / rate, tB = (_frame + b0 + n) / rate;
      _scoreUntil(tB + 2.5);
      final dryL = Float64List(n), dryR = Float64List(n), send = Float64List(n);

      for (final tone in _tones) {
        if (tone.start >= tB || tone.end <= tA) continue;
        final e0 = tone.env(tA), e1 = tone.env(tB), bl0 = tone.bloom(tA), bl1 = tone.bloom(tB);
        var c = tone.c, s = tone.s;
        for (var i = 0; i < n; i++) {
          final t = tA + i / rate;
          final k = i / n;
          final env = t < tone.start ? 0.0 : e0 + (e1 - e0) * k;
          final bloom = bl0 + (bl1 - bl0) * k;
          // a sine with a breath of overtones, and the octave above for the bloom
          final s2 = 2 * s * c, c2 = 1 - 2 * s * s;
          final s3 = s * (3 - 4 * s * s), s4 = 2 * s2 * c2;
          final x = env * ((s + 0.1 * s2 + 0.04 * s3 + 0.015 * s4) * 0.87 + bloom * s2);
          dryL[i] += x * tone.gl;
          dryR[i] += x * tone.gr;
          send[i] += x * 0.75;
          if (t >= tone.start) {
            final nc = c * tone.wc - s * tone.ws;
            s = s * tone.wc + c * tone.ws;
            c = nc;
          }
        }
        // keep the phasor on the circle
        final m = 1 / math.sqrt(c * c + s * s);
        tone.c = c * m;
        tone.s = s * m;
      }

      for (final d in _drones) {
        if (d.from >= tB || d.to <= tA) continue;
        d.tune(tA, sampleRate);
        final g0 = d.gain(tA), g1 = d.gain(tB);
        for (var i = 0; i < n; i++) {
          var x = 0.0;
          for (var p = 0; p < _drone.length; p++) {
            final (ratio, tri, level) = _drone[p];
            final ph = d.phase[p];
            x += level * (tri ? (ph < 0.5 ? 4 * ph - 1 : 3 - 4 * ph) : math.sin(2 * math.pi * ph));
            var np = ph + d.hz * ratio / rate;
            if (np >= 1) np -= 1;
            d.phase[p] = np;
          }
          final y = d.b0 * x + d.b1 * d.x1 + d.b2 * d.x2 - d.a1 * d.y1 - d.a2 * d.y2;
          d.x2 = d.x1;
          d.x1 = x;
          d.y2 = d.y1;
          d.y1 = y;
          final v = y * (g0 + (g1 - g0) * i / n);
          dryL[i] += v;
          dryR[i] += v;
          send[i] += v * 0.35;
        }
      }

      // the room, then the level, the drive and the compressor
      var peak = 0.0;
      final mixL = Float64List(n), mixR = Float64List(n);
      for (var i = 0; i < n; i++) {
        final (wl, wr) = _room.process(send[i]);
        final l = (dryL[i] + wl * 0.12) * volume * 2, r = (dryR[i] + wr * 0.12) * volume * 2;
        mixL[i] = l;
        mixR[i] = r;
        peak = math.max(peak, math.max(l.abs(), r.abs()));
      }
      final db = peak > 1e-6 ? 20 * math.log(peak) / math.ln10 : -120.0;
      final k = db > _envDb ? att : rel;
      _envDb = db + (_envDb - db) * k;
      final over = _envDb - -22;
      double reduce;
      if (over <= -6) {
        reduce = 0;
      } else if (over < 6) {
        reduce = (1 / 2.5 - 1) * math.pow(over + 6, 2) / 24;
      } else {
        reduce = (1 / 2.5 - 1) * over;
      }
      final gain = math.pow(10, reduce / 20) * trim;
      for (var i = 0; i < n; i++) {
        // the piece enters over four seconds
        final t = tA + i / rate;
        final fadeIn = t <= _t0 ? 0.0 : math.min(1.0, (t - _t0) / 4);
        out[(b0 + i) * 2] = _soft(mixL[i] * gain * fadeIn);
        out[(b0 + i) * 2 + 1] = _soft(mixR[i] * gain * fadeIn);
      }
      _tones.removeWhere((x) => x.end < tB);
      _drones.removeWhere((x) => x.to < tB);
    }
    _frame += frames;
    return out;
  }

  /// A safety net past −3 dBFS; the piece itself peaks far below it.
  static double _soft(double x) {
    const k = 0.7;
    final a = x.abs();
    if (a <= k) return x;
    final y = k + (1 - k) * _tanh((a - k) / (1 - k));
    return x < 0 ? -y : y;
  }

  static double _tanh(double x) {
    final e = math.exp(2 * x);
    return (e - 1) / (e + 1);
  }
}
