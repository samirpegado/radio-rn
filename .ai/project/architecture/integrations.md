# Integrations

## External services

- Supabase: catálogo `radio_stations` e revisão `radio_get_catalog_revision`.
- Streams Icecast / SHOUTcast / HLS das emissoras.
- Cliente de e-mail do aparelho para contato (`sgapps@gmail.com`).
- Pix externo: o app só copia a chave CNPJ.

## Internal services

- Cache do catálogo, revisão e favoritos em `shared_preferences`.
- Player `just_audio` + `audio_service` no celular.

## Contracts and interfaces

- `POST /rest/v1/rpc/radio_get_catalog_revision`
- `GET /rest/v1/radio_stations?is_active=eq.true&order=sort_order.asc,name.asc`
- Doação não altera capabilities do app.
