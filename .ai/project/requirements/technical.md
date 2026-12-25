# Technical Requirements

## Required capabilities

- App Flutter Android com tema, i18n pt-BR/en, Início, leitor/editor, Ajustes e Doação.
- Abrir PDF local, renderizar, anotar, salvar, compartilhar e imprimir.
- Recentes, última página, busca e favoritos no MVP descrito em `PROJECT.md`.
- Integrar o kit de `LEIA-ME.md` (`pubspec`, assets, l10n, ícones, splash).

## Integrations

- Seletor e intents Android para `application/pdf`.
- `url_launcher` para e-mail de contato; fallback copia o endereço.
- Pix por cópia de chave, sem gateway de pagamento.
- Sem backend próprio.

## Environments

- Desenvolvimento local com Flutter stable e emulador/aparelho Android.
- Publicação na Play Store com `applicationId` `com.sgapps.pdf_free`, AAB assinado com keystore de upload.
- PDF via `pdfrx`; estado via Riverpod.

## Explicit context decisions

Record decisions that cannot be inferred from repository files in `.ai/project/context-decisions.json`. Keep a value as `undecided` only while the corresponding question remains open.

<!-- BEGIN: AUTO-TECH-BASELINE -->
Baseline técnico inferido automaticamente:

- **Detected variant**: `flutter-app`
- **Primary runtime**: Flutter / Dart toolchain
- **Primary language**: Dart
- **pubspec name**: `pdf_free`
- **Dart/Flutter SDK constraint**: `^3.14.3`
- **Key pubspec dependencies**: file_picker, flutter, flutter_localizations, flutter_riverpod, flutter_svg, intl, material_ui, paperlet, path_provider, pdfrx, printing, share_plus, shared_preferences, url_launcher
- **Key pubspec dev_dependencies**: flutter_test, flutter_lints, flutter_launcher_icons, flutter_native_splash, generate, uses-material-design, assets, fonts, android, ios, image_path, adaptive_icon_background, adaptive_icon_foreground, adaptive_icon_foreground_inset, adaptive_icon_monochrome

Lacunas restantes:

- Nenhuma lacuna crítica detectada pelo bootstrap automático.
<!-- END: AUTO-TECH-BASELINE -->
