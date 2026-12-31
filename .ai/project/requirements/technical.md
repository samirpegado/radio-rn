# Technical Requirements

## Required capabilities

- App Flutter com tema do kit, lista de rádios, busca, cidades, favoritos, player e doação.
- Cache local do catálogo e checagem de revisão ao abrir.
- PWA instalável na versão web, com layout largo de lista + player.
- Política de privacidade no app e em `web/privacy.html`.
- Android Auto com árvore Favoritos, Cidades e Todas.
- Integrar o kit de `radio_rn_kit/LEIA-ME.md`.

## Integrations

- Supabase REST: `radio_get_catalog_revision` e `radio_stations`.
- Streams públicos das emissoras.
- `url_launcher` para e-mail de contato; fallback copia o endereço.
- Pix por cópia de chave, sem gateway de pagamento.

## Environments

- Desenvolvimento local com Flutter stable, Chrome e Android.
- Publicação: Play Store e PWA. Sem App Store e sem CarPlay.
- Chaves públicas do Supabase em `lib/environment.dart`.
- Publicação com `applicationId` `com.sgapps.radio_rn`.
