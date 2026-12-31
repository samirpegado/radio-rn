import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

class LiveAudio {
  web.HTMLAudioElement? _audio;
  bool _playing = false;
  bool _buffering = false;
  double _volume = 1;
  String? _url;

  bool get supported => true;
  bool get playing => _playing;
  bool get buffering => _buffering;
  double get volume => _volume;

  Future<void> playUrl(String url) async {
    await stop();
    _url = url;
    _buffering = true;
    final audio = web.HTMLAudioElement()
      ..src = url
      ..preload = 'auto'
      ..volume = _volume;
    _audio = audio;

    final ready = Completer<void>();
    audio.onPlaying.listen((_) {
      _playing = true;
      _buffering = false;
      if (!ready.isCompleted) ready.complete();
    });
    audio.onWaiting.listen((_) {
      _buffering = true;
    });
    audio.onError.listen((_) {
      _playing = false;
      _buffering = false;
      if (!ready.isCompleted) {
        ready.completeError(StateError('Falha ao carregar o stream.'));
      }
    });

    try {
      await audio.play().toDart;
      await ready.future.timeout(const Duration(seconds: 20));
    } catch (_) {
      _playing = false;
      _buffering = false;
      rethrow;
    }
  }

  Future<void> play() async {
    final audio = _audio;
    if (audio == null) {
      final url = _url;
      if (url != null) await playUrl(url);
      return;
    }
    _buffering = true;
    await audio.play().toDart;
    _playing = true;
    _buffering = false;
  }

  Future<void> pause() async {
    _audio?.pause();
    _playing = false;
    _buffering = false;
  }

  Future<void> stop() async {
    final audio = _audio;
    if (audio != null) {
      audio.pause();
      audio.removeAttribute('src');
      audio.load();
    }
    _audio = null;
    _playing = false;
    _buffering = false;
  }

  Future<void> setVolume(double value) async {
    _volume = value.clamp(0, 1);
    _audio?.volume = _volume;
  }
}
