import 'package:flutter/foundation.dart';

import 'catalog_api.dart';
import 'catalog_cache.dart';
import 'models/station.dart';

class CatalogRepository extends ChangeNotifier {
  CatalogRepository({
    required this._api,
    CatalogCache? cache,
  }) : _cache = cache ?? CatalogCache();

  final CatalogApi _api;
  final CatalogCache _cache;

  List<Station> stations = const [];
  int? revision;
  bool loading = true;
  bool syncing = false;
  String? error;

  List<String> get cities {
    final values = stations.map((station) => station.city).toSet().toList()
      ..sort();
    return values;
  }

  Future<void> loadCache() async {
    stations = await _cache.readStations();
    revision = await _cache.readRevision();
    loading = stations.isEmpty;
    notifyListeners();
  }

  Future<void> sync() async {
    syncing = true;
    error = null;
    notifyListeners();
    try {
      final remoteRevision = await _api.fetchRevision();
      if (revision != null && remoteRevision == revision && stations.isNotEmpty) {
        loading = false;
        return;
      }
      final remoteStations = await _api.fetchStations();
      stations = remoteStations;
      revision = remoteRevision;
      await _cache.write(revision: remoteRevision, stations: remoteStations);
      loading = false;
    } catch (_) {
      loading = false;
      if (stations.isEmpty) {
        error = 'Não foi possível carregar as rádios. Tente de novo.';
      }
    } finally {
      syncing = false;
      notifyListeners();
    }
  }
}
