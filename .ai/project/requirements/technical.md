# Technical Requirements

## Required capabilities

- App Flutter com tema do kit, lista de rádios, busca, cidades, favoritos, player e doação.
- Cache local do catálogo e checagem de revisão ao abrir.
- PWA instalável na versão web.
- Integrar o kit de `radio_rn_kit/LEIA-ME.md`.

## Integrations

- Supabase REST: `radio_get_catalog_revision` e `radio_stations`.
- Streams públicos das emissoras.
- `url_launcher` para e-mail de contato; fallback copia o endereço.
- Pix por cópia de chave, sem gateway de pagamento.

## Environments

- Desenvolvimento local com Flutter stable, Chrome, Android e iOS.
- Chaves públicas em `dart_defines.json` (não versionado).
- Publicação com `applicationId` `com.sgapps.radio_rn`.
