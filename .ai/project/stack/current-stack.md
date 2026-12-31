# Current Stack

## Declared stack

Document the real stack currently used by the repository.

<!-- BEGIN: AUTO-STACK -->
- **Detected variant**: `flutter-app`
- **Primary runtime**: Flutter / Dart toolchain
- **Primary language**: Dart
- **pubspec name**: `radio_rn`
- **Dart/Flutter SDK constraint**: `^3.14.4`
- **Key pubspec dependencies**: audio_service, audio_session, flutter_svg, http, just_audio, material_ui, share_plus, shared_preferences, url_launcher, web
- **Key pubspec dev_dependencies**: flutter_test, flutter_lints, flutter_launcher_icons, flutter_native_splash
<!-- END: AUTO-STACK -->

## Decisions and notes

- App Flutter (`radio_rn`) para Android e web/PWA. Sem publicação iOS.
- UI Material 3 com tema do kit em `lib/theme/radio_rn_theme.dart` e `material_ui`.
- Áudio: `just_audio`, `audio_session` e `audio_service`.
- Android Auto: `MediaBrowserService` do `audio_service` e árvore em `lib/audio/car_browse_tree.dart`.
- Catálogo: REST do Supabase com `http`; cache e favoritos em `shared_preferences`.
- Sem Riverpod neste app: `CatalogRepository` e `RadioPlayer` são `ChangeNotifier`.
- `applicationId`: `com.sgapps.radio_rn`. Sem publicação na App Store.
- Especificação de produto: `PROJECT.md`.
