class LiveAudio {
  bool get supported => false;
  bool get playing => false;
  bool get buffering => false;
  double get volume => 1;

  Future<void> playUrl(String url) async {
    throw UnsupportedError('LiveAudio web indisponível nesta plataforma.');
  }

  Future<void> play() async {}
  Future<void> pause() async {}
  Future<void> stop() async {}
  Future<void> setVolume(double value) async {}
}
