# Project Structure

## Intent

Describe the real structural organization of the repository and the architectural boundaries.

<!-- BEGIN: AUTO-STRUCTURE -->
## Detected top-level directories
- `android/`
- `assets/`
- `ios/`
- `lib/`
- `radio_rn_kit/`
- `supabase/`
- `test/`
- `web/`

## Detected top-level files
- `AGENTS.md`
- `PLAN.md`
- `PROJECT.md`
- `README.md`
- `pubspec.yaml`
<!-- END: AUTO-STRUCTURE -->

## Manual notes

- `lib/`: lista, player, favoritos, doação, cache do catálogo, árvore do Android Auto, tema do kit e `environment.dart` com a URL e a chave pública do Supabase.
- `assets/`: marca, ícones, fontes Sora e arte de launcher/splash.
- `radio_rn_kit/`: kit original de identidade.
- `supabase/`: schema e seed do catálogo.
- `ios/`: pasta gerada pelo Flutter; fora da publicação.
- `web/`: PWA (`manifest.json`, `sw.js`, ícones, `privacy.html`).
- `PROJECT.md`: especificação do produto.
- `PLAN.md`: fases de implementação.
