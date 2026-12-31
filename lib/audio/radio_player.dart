import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

import '../data/models/station.dart';
import 'live_audio.dart';

class RadioPlayer extends BaseAudioHandler with ChangeNotifier {
  RadioPlayer() {
    _player.playbackEventStream.listen((_) => _broadcastState());
    _player.processingStateStream.listen((_) => _broadcastState());
    _player.icyMetadataStream.listen((metadata) {
      final title = metadata?.info?.title?.trim();
      icyTitle = (title == null || title.isEmpty) ? null : title;
      _broadcastState();
      notifyListeners();
    });
  }

  final AudioPlayer _player = AudioPlayer();
  final LiveAudio _webAudio = LiveAudio();
  List<Station> stationQueue = const [];
  Station? current;
  String? icyTitle;
  String? error;
  Timer? _sleepTimer;
  DateTime? sleepUntil;

  bool get playing => kIsWeb ? _webAudio.playing : _player.playing;
  bool get buffering => kIsWeb
      ? _webAudio.buffering
      : _player.processingState == ProcessingState.loading ||
          _player.processingState == ProcessingState.buffering;
  double get volume => kIsWeb ? _webAudio.volume : _player.volume;

  Future<void> configureSession() async {
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.music());
  }

  Future<void> playStation(Station station, {List<Station>? fromQueue}) async {
    if (fromQueue != null) stationQueue = List<Station>.from(fromQueue);
    current = station;
    error = null;
    icyTitle = null;
    notifyListeners();
    mediaItem.add(_mediaItemFor(station));
    try {
      await _playUrl(station.streamUrl);
    } catch (_) {
      final backup = station.streamUrlBackup;
      if (backup == null || backup.isEmpty) {
        error = 'Não foi possível tocar ${station.name}.';
        notifyListeners();
        rethrow;
      }
      try {
        await _playUrl(backup);
      } catch (_) {
        error = 'Não foi possível tocar ${station.name}.';
        notifyListeners();
        rethrow;
      }
    }
  }

  Future<void> _playUrl(String url) async {
    if (kIsWeb) {
      await _webAudio.playUrl(url);
    } else {
      await _player.setUrl(url);
      await _player.play();
    }
    _broadcastState();
    notifyListeners();
  }

  @override
  Future<void> play() async {
    if (current == null) return;
    error = null;
    if (kIsWeb) {
      if (!_webAudio.playing) {
        await playStation(current!, fromQueue: stationQueue);
      }
      return;
    }
    if (_player.processingState == ProcessingState.idle) {
      await playStation(current!, fromQueue: stationQueue);
      return;
    }
    await _player.play();
    notifyListeners();
  }

  @override
  Future<void> pause() async {
    if (kIsWeb) {
      await _webAudio.pause();
    } else {
      await _player.pause();
    }
    notifyListeners();
  }

  @override
  Future<void> stop() async {
    _sleepTimer?.cancel();
    sleepUntil = null;
    if (kIsWeb) {
      await _webAudio.stop();
    } else {
      await _player.stop();
    }
    await super.stop();
    notifyListeners();
  }

  Future<void> toggle() async {
    if (playing) {
      await pause();
    } else {
      await play();
    }
  }

  @override
  Future<void> skipToNext() => _skip(1);

  @override
  Future<void> skipToPrevious() => _skip(-1);

  Future<void> _skip(int delta) async {
    if (stationQueue.isEmpty || current == null) return;
    final index = stationQueue.indexWhere((station) => station.id == current!.id);
    if (index < 0) return;
    final next = stationQueue[(index + delta) % stationQueue.length];
    await playStation(next, fromQueue: stationQueue);
  }

  Future<void> setVolume(double value) async {
    if (kIsWeb) {
      await _webAudio.setVolume(value);
    } else {
      await _player.setVolume(value.clamp(0, 1));
    }
    notifyListeners();
  }

  void startSleepTimer(Duration duration) {
    _sleepTimer?.cancel();
    sleepUntil = DateTime.now().add(duration);
    _sleepTimer = Timer(duration, () {
      pause();
      sleepUntil = null;
      notifyListeners();
    });
    notifyListeners();
  }

  void cancelSleepTimer() {
    _sleepTimer?.cancel();
    _sleepTimer = null;
    sleepUntil = null;
    notifyListeners();
  }

  MediaItem _mediaItemFor(Station station) {
    return MediaItem(
      id: station.id,
      title: icyTitle ?? station.name,
      artist: station.subtitle,
      artUri: station.logoUrl == null ? null : Uri.tryParse(station.logoUrl!),
    );
  }

  void _broadcastState() {
    final station = current;
    if (station != null) {
      mediaItem.add(_mediaItemFor(station));
    }
    playbackState.add(
      playbackState.value.copyWith(
        controls: [
          MediaControl.skipToPrevious,
          if (playing) MediaControl.pause else MediaControl.play,
          MediaControl.stop,
          MediaControl.skipToNext,
        ],
        systemActions: const {
          MediaAction.seek,
          MediaAction.skipToNext,
          MediaAction.skipToPrevious,
        },
        androidCompactActionIndices: const [0, 1, 3],
        processingState: kIsWeb
            ? (buffering
                ? AudioProcessingState.buffering
                : playing
                    ? AudioProcessingState.ready
                    : AudioProcessingState.idle)
            : switch (_player.processingState) {
                ProcessingState.idle => AudioProcessingState.idle,
                ProcessingState.loading => AudioProcessingState.loading,
                ProcessingState.buffering => AudioProcessingState.buffering,
                ProcessingState.ready => AudioProcessingState.ready,
                ProcessingState.completed => AudioProcessingState.completed,
              },
        playing: playing,
      ),
    );
  }

  Future<void> disposePlayer() async {
    _sleepTimer?.cancel();
    await _webAudio.stop();
    await _player.dispose();
  }
}
