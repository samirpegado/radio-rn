import 'package:audio_service/audio_service.dart';

import '../data/models/station.dart';

/// Árvore rasa do Android Auto: Favoritos, Cidades, Todas.
class CarBrowseTree {
  static const favoritesId = 'favorites';
  static const citiesId = 'cities';
  static const allId = 'all';
  static const cityPrefix = 'city:';
  static const fallbackArtUri =
      'android.resource://com.sgapps.radio_rn/mipmap/ic_launcher';

  static String cityId(String city) => '$cityPrefix$city';

  static String? cityFromId(String mediaId) {
    if (!mediaId.startsWith(cityPrefix)) return null;
    return mediaId.substring(cityPrefix.length);
  }

  List<MediaItem> children({
    required String parentMediaId,
    required List<Station> stations,
    required Set<String> favoriteIds,
    Station? current,
  }) {
    if (parentMediaId == AudioService.browsableRootId) {
      return const [
        MediaItem(id: favoritesId, title: 'Favoritos', playable: false),
        MediaItem(id: citiesId, title: 'Cidades', playable: false),
        MediaItem(id: allId, title: 'Todas', playable: false),
      ];
    }
    if (parentMediaId == AudioService.recentRootId) {
      return current == null ? const [] : [stationItem(current)];
    }
    if (parentMediaId == citiesId) {
      return cityFolders(stations);
    }
    return [
      for (final station in stationsFor(
        parentMediaId: parentMediaId,
        stations: stations,
        favoriteIds: favoriteIds,
      ))
        stationItem(station),
    ];
  }

  List<Station> stationsFor({
    required String parentMediaId,
    required List<Station> stations,
    required Set<String> favoriteIds,
  }) {
    if (parentMediaId == favoritesId) {
      return [
        for (final station in stations)
          if (favoriteIds.contains(station.id)) station,
      ];
    }
    if (parentMediaId == allId) return stations;
    final city = cityFromId(parentMediaId);
    if (city != null) {
      return [
        for (final station in stations)
          if (station.city == city) station,
      ];
    }
    return const [];
  }

  List<MediaItem> cityFolders(List<Station> stations) {
    final cities = stations.map((station) => station.city).toSet().toList()
      ..sort();
    return [
      for (final city in cities)
        MediaItem(id: cityId(city), title: city, playable: false),
    ];
  }

  MediaItem? itemFor({
    required String mediaId,
    required List<Station> stations,
    Station? current,
  }) {
    if (mediaId == AudioService.browsableRootId) {
      return const MediaItem(
        id: AudioService.browsableRootId,
        title: 'Radio RN',
        playable: false,
      );
    }
    if (mediaId == favoritesId) {
      return const MediaItem(id: favoritesId, title: 'Favoritos', playable: false);
    }
    if (mediaId == citiesId) {
      return const MediaItem(id: citiesId, title: 'Cidades', playable: false);
    }
    if (mediaId == allId) {
      return const MediaItem(id: allId, title: 'Todas', playable: false);
    }
    final city = cityFromId(mediaId);
    if (city != null) {
      return MediaItem(id: mediaId, title: city, playable: false);
    }
    for (final station in stations) {
      if (station.id == mediaId) return stationItem(station);
    }
    if (current?.id == mediaId) return stationItem(current!);
    return null;
  }

  Station? stationById(List<Station> stations, String mediaId) {
    for (final station in stations) {
      if (station.id == mediaId) return station;
    }
    return null;
  }

  MediaItem stationItem(Station station) {
    final logo = station.logoUrl?.trim();
    final logoUri = (logo == null || logo.isEmpty) ? null : Uri.tryParse(logo);
    return MediaItem(
      id: station.id,
      title: station.name,
      artist: station.subtitle,
      album: station.city,
      displayTitle: station.name,
      displaySubtitle: station.subtitle,
      playable: true,
      isLive: true,
      artUri: logoUri ?? Uri.parse(fallbackArtUri),
    );
  }
}
