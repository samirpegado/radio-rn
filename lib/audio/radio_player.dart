import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:rxdart/rxdart.dart';

import '../data/catalog_repository.dart';
import '../data/models/station.dart';
import '../favorites_controller.dart';
import 'car_browse_tree.dart';
import 'live_audio.dart';

class RadioPlayer extends BaseAudioHandler with ChangeNotifier {
  RadioPlayer({
    this.catalog,
    FavoritesController? favorites,
  }) : favorites = favorites ?? FavoritesController.instance {
    _player.playbackEventStream.listen((_) => _broadcastState());
    _player.processingStateStream.listen((_) => _broadcastState());
    _player.icyMetadataStream.listen((metadata) {
      final title = metadata?.info?.title?.trim();
      icyTitle = (title == null || title.isEmpty) ? null : title;
      _broadcastState();
      notifyListeners();
    });
    catalog?.addListener(_notifyBrowseChanged);
    this.favorites.addListener(_notifyBrowseChanged);
  }

  final CatalogRepository? catalog;
  final FavoritesController favorites;
  final CarBrowseTree _browseTree = CarBrowseTree();
  final BehaviorSubject<Map<String, dynamic>> _browseChanged =
      BehaviorSubject.seeded(const {});
  final AudioPlayer _player = AudioPlayer();
  final LiveAudio _webAudio = LiveAudio();
  List<Station> stationQueue = const [];
  List<Station> _browseQueue = const [];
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

  @override
  Future<List<MediaItem>> getChildren(
    String parentMediaId, [
    Map<String, dynamic>? options,
  ]) async {
    await _ensureCatalog();
    final stations = catalog?.stations ?? const <Station>[];
    final items = _browseTree.children(
      parentMediaId: parentMediaId,
      stations: stations,
      favoriteIds: favorites.value,
      current: current,
    );
    final playable = _browseTree.stationsFor(
      parentMediaId: parentMediaId,
      stations: stations,
      favoriteIds: favorites.value,
    );
    if (playable.isNotEmpty) _browseQueue = playable;
    return items;
  }

  @override
  ValueStream<Map<String, dynamic>> subscribeToChildren(String parentMediaId) =>
      _browseChanged;

  @override
  Future<MediaItem?> getMediaItem(String mediaId) async {
    await _ensureCatalog();
    return _browseTree.itemFor(
      mediaId: mediaId,
      stations: catalog?.stations ?? const <Station>[],
      current: current,
    );
  }

  @override
  Future<void> playFromMediaId(
    String mediaId, [
    Map<String, dynamic>? extras,
  ]) async {
    await _ensureCatalog();
    final stations = catalog?.stations ?? const <Station>[];
    final station = _browseTree.stationById(stations, mediaId);
    if (station == null) return;
    final queue = _browseQueue.any((item) => item.id == station.id)
        ? _browseQueue
        : stations;
    await playStation(station, fromQueue: queue);
  }

  Future<void> _ensureCatalog() async {
    final repository = catalog;
    if (repository == null || repository.stations.isNotEmpty) return;
    await repository.loadCache();
    if (repository.stations.isEmpty) {
      await repository.sync();
    }
  }

  void _notifyBrowseChanged() {
    if (!_browseChanged.isClosed) {
      _browseChanged.add(const {});
    }
  }

  MediaItem _mediaItemFor(Station station) {
    final item = _browseTree.stationItem(station);
    final liveTitle = icyTitle;
    if (liveTitle == null) return item;
    return item.copyWith(title: liveTitle, displayTitle: liveTitle);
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
    catalog?.removeListener(_notifyBrowseChanged);
    favorites.removeListener(_notifyBrowseChanged);
    await _browseChanged.close();
    await _webAudio.stop();
    await _player.dispose();
  }
}
