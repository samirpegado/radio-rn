import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../models/recent_document.dart';

class RecentsStore {
  static const _key = 'recent_documents';

  Future<List<RecentDocument>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return [
        for (final item in decoded)
          if (item is Map)
            RecentDocument.fromJson(Map<String, Object?>.from(item)),
      ];
    } catch (_) {
      return [];
    }
  }

  Future<void> save(List<RecentDocument> documents) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode([for (final doc in documents) doc.toJson()]),
    );
  }
}

List<RecentDocument> upsertRecent(
  List<RecentDocument> current,
  RecentDocument incoming,
) {
  final next = [
    incoming,
    for (final doc in current)
      if (doc.id != incoming.id) doc,
  ];
  next.sort((a, b) {
    if (a.favorite != b.favorite) return a.favorite ? -1 : 1;
    return b.openedAt.compareTo(a.openedAt);
  });
  return next;
}

List<RecentDocument> filterRecents(List<RecentDocument> documents, String query) {
  final needle = query.trim().toLowerCase();
  if (needle.isEmpty) return documents;
  return [
    for (final doc in documents)
      if (doc.name.toLowerCase().contains(needle)) doc,
  ];
}
