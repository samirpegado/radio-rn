import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Guarda no aparelho os ids das radios favoritas.
class FavoritesController extends ValueNotifier<Set<String>> {
  FavoritesController._() : super(<String>{});
  static final instance = FavoritesController._();
  static const _key = 'favorites';

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    value = (prefs.getStringList(_key) ?? const []).toSet();
  }

  bool contains(String id) => value.contains(id);

  Future<void> toggle(String id) async {
    final next = {...value};
    if (!next.remove(id)) next.add(id);
    value = next;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, next.toList());
  }
}
