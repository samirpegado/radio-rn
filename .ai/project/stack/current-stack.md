# Current Stack

## Declared stack

Document the real stack currently used by the repository.

<!-- BEGIN: AUTO-STACK -->
- **Detected variant**: `flutter-app`
- **Primary runtime**: Flutter / Dart toolchain
- **Primary language**: Dart
- **pubspec name**: `pdf_free`
- **Dart/Flutter SDK constraint**: `^3.14.3`
- **Key pubspec dependencies**: file_picker, flutter, flutter_localizations, flutter_riverpod, flutter_svg, intl, material_ui, paperlet, path_provider, pdfrx, printing, share_plus, shared_preferences, url_launcher
- **Key pubspec dev_dependencies**: flutter_test, flutter_lints, flutter_launcher_icons, flutter_native_splash, generate, uses-material-design, assets, fonts, android, ios, image_path, adaptive_icon_background, adaptive_icon_foreground, adaptive_icon_foreground_inset, adaptive_icon_monochrome
<!-- END: AUTO-STACK -->

## Decisions and notes

- App Flutter Android (`pdf_free`), SDK Dart `^3.14.3`, Flutter stable.
- UI Material 3 com tema próprio em `lib/theme/pdf_free_theme.dart`.
- Dependências principais: `pdfrx`, `paperlet`, `flutter_riverpod`, `file_picker`, `share_plus`, `printing`, kit de identidade.
- State management: Riverpod (`flutter_riverpod`).
- PDF: `pdfrx` para leitura; `paperlet` grava anotações no arquivo.
- `applicationId`: `com.sgapps.pdf_free`.
- Especificação de produto: `PROJECT.md`.
