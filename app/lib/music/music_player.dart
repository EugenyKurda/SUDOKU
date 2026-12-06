// Plays «Тихий сад» through flutter_soloud. The piece is rendered in its own
// isolate a second at a time and streamed as raw stereo float PCM, a few
// seconds ahead of the speaker. It enters over four seconds, as rendered, and
// leaves over 1.2 seconds; then the stream and the isolate are freed whole.
import 'dart:async';
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:flutter_soloud/flutter_soloud.dart';

import 'quiet_garden.dart';

/// The app's one player. Tests use a silent one.
abstract class MusicPlayer {
  void play();
  void stop();
}

class SilentPlayer implements MusicPlayer {
  bool playing = false;
  @override
  void play() => playing = true;
  @override
  void stop() => playing = false;
}

class SoloudPlayer implements MusicPlayer {
  static const _rate = 44100, _ahead = 4.0, _chunk = 1;

  bool _want = false;
  _Session? _session;
  Future<void>? _init;

  @override
  void play() {
    _want = true;
    _start();
  }

  @override
  void stop() {
    _want = false;
    final s = _session;
    _session = null;
    s?.end();
  }

  Future<void> _start() async {
    if (_session != null) return;
    try {
      await (_init ??= SoLoud.instance.isInitialized
          ? Future.value()
          : SoLoud.instance.init(sampleRate: _rate, channels: Channels.stereo, bufferSize: 4096));
    } catch (e) {
      _init = null;
      debugPrint('music: no audio ($e)');
      return;
    }
    if (!_want || _session != null) return;
    _session = _Session(_rate, _ahead, _chunk)..begin();
  }
}

/// One playing of the piece: its own stream and its own renderer.
class _Session {
  final int rate;
  final double ahead;
  final int chunk;
  _Session(this.rate, this.ahead, this.chunk);

  AudioSource? _source;
  SoundHandle? _handle;
  Isolate? _isolate;
  SendPort? _ask;
  ReceivePort? _inbox;
  Timer? _feed;
  double _asked = 0;
  bool _dead = false;

  Future<void> begin() async {
    final inbox = ReceivePort();
    _inbox = inbox;
    _isolate = await Isolate.spawn(_render, (inbox.sendPort, rate));
    if (_dead) return _free();
    final s = SoLoud.instance;
    _source = s.setBufferStream(
      maxBufferSizeDuration: const Duration(seconds: 30),
      bufferingType: BufferingType.released,
      bufferingTimeNeeds: 0.5,
      sampleRate: rate,
      channels: Channels.stereo,
      format: BufferType.f32le,
    );
    inbox.listen((msg) {
      if (msg is SendPort) {
        _ask = msg;
        _top();
      } else if (msg is TransferableTypedData && !_dead) {
        final bytes = msg.materialize().asUint8List();
        s.addAudioDataStream(_source!, bytes);
        _handle ??= s.play(_source!);
      }
    });
    _feed = Timer.periodic(const Duration(milliseconds: 500), (_) => _top());
  }

  /// Keeps a few seconds rendered ahead of what has been heard.
  void _top() {
    final src = _source, ask = _ask;
    if (_dead || src == null || ask == null) return;
    final heard = _handle == null ? 0.0 : SoLoud.instance.getStreamTimeConsumed(src).inMilliseconds / 1000;
    while (_asked < heard + ahead) {
      ask.send(chunk * rate);
      _asked += chunk;
    }
  }

  void end() {
    if (_dead) return;
    _dead = true;
    _feed?.cancel();
    final h = _handle;
    if (h != null) SoLoud.instance.fadeVolume(h, 0, const Duration(milliseconds: 1200));
    Timer(const Duration(milliseconds: 1400), _free);
  }

  void _free() {
    _ask?.send(null);
    _inbox?.close();
    _isolate?.kill(priority: Isolate.beforeNextEvent);
    final src = _source;
    if (src != null) SoLoud.instance.disposeSource(src);
    _source = null;
  }

  static void _render((SendPort, int) args) {
    final (out, rate) = args;
    final inbox = ReceivePort();
    out.send(inbox.sendPort);
    final piece = QuietGarden(sampleRate: rate);
    inbox.listen((msg) {
      if (msg is int) {
        final Float32List pcm = piece.render(msg);
        out.send(TransferableTypedData.fromList([pcm.buffer.asUint8List()]));
      } else {
        inbox.close();
      }
    });
  }
}
