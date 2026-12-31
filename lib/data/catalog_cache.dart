import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'models/station.dart';

class CatalogCache {
  static const _revisionKey = 'catalog_revision';
  static const _stationsKey = 'catalog_stations';
  static const _syncedAtKey = 'catalog_synced_at';

  Future<int?> readRevision() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_revisionKey);
  }

  Future<List<Station>> readStations() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_stationsKey);
    if (raw == null || raw.isEmpty) return const [];
    final decoded = jsonDecode(raw);
    if (decoded is! List) return const [];
    return decoded
        .whereType<Map>()
        .map((item) => Station.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<void> write({
    required int revision,
    required List<Station> stations,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_revisionKey, revision);
    await prefs.setString(
      _stationsKey,
      jsonEncode(stations.map((station) => station.toJson()).toList()),
    );
    await prefs.setString(_syncedAtKey, DateTime.now().toUtc().toIso8601String());
  }
}
