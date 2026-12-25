import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Idioma escolhido. `null` segue o idioma do aparelho.
class LocaleController extends ValueNotifier<Locale?> {
  LocaleController._() : super(null);
  static final instance = LocaleController._();
  static const _key = 'locale';

  Future<void> load() async {
    final code = (await SharedPreferences.getInstance()).getString(_key);
    if (code == 'pt') value = const Locale('pt', 'BR');
    if (code == 'en') value = const Locale('en');
  }

  Future<void> set(Locale locale) async {
    value = locale;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, locale.languageCode);
  }
}
