# Radio RN

App Flutter para ouvir, ao vivo, as rádios do Rio Grande do Norte. Gratuito, sem anúncios e sem conta. Roda no celular, no carro e na web como PWA instalável.

O catálogo (nome, cidade, frequência e URL do stream) vem do Supabase. Favoritos ficam só no aparelho ou no navegador. A reprodução usa o stream público da própria emissora, o mesmo tipo de transmissão que os sites das rádios já oferecem no navegador.

## Estado atual

O app já abre com o tema do kit, lista o catálogo do Supabase, busca, filtra por cidade, guarda favoritos e toca o stream. A especificação está em [`PROJECT.md`](PROJECT.md). O plano está em [`PLAN.md`](PLAN.md). Android Auto e CarPlay ainda não foram ligados.

## O que o app faz

- Lista as rádios do RN com busca e filtro por cidade
- Toca o stream ao vivo, com mini player, timer de sono e controles
- No celular, usa `audio_service` para segundo plano e notificação
- Guarda favoritos localmente
- Consulta o Supabase ao abrir: baixa a lista de novo só se a revisão do catálogo mudou
- Funciona com o cache local quando não há rede
- Oferece a versão web como PWA: instalável, com cache do app e o mesmo catálogo
- Oferece doação voluntária via Pix (Android e web) e contato por e-mail

## Stack

| Camada | Tecnologia |
| --- | --- |
| App | Flutter / Dart (Android, iOS e web) |
| Áudio | `just_audio` + `audio_service` + `audio_session` no celular; áudio HTML5 na web |
| Web | PWA: `manifest.json`, `web/sw.js`, ícones do kit |
| Carro | Android Auto via `audio_service`; CarPlay via `flutter_carplay` (ainda não integrado) |
| Backend | Supabase (Postgres + API REST, leitura anônima) |
| Cache e favoritos | `shared_preferences` |
| Identidade | kit em `radio_rn_kit/` (tema, fontes Sora, ícones, splash) |

## Pré-requisitos

- Flutter stable (SDK Dart `^3.14.4`)
- Xcode (iOS / CarPlay) e Android Studio (Android / Android Auto)
- Chrome ou outro navegador para a versão web / PWA
- Projeto Supabase com o schema descrito em `PROJECT.md`

## Configuração

1. Copie `dart_defines.example.json` para `dart_defines.json` e preencha a URL e a chave pública do Supabase. Esse arquivo não entra no git.
2. O schema já está no Supabase: `radio_stations`, `radio_catalog_meta` e a função `radio_get_catalog_revision`. SQL de referência em [`supabase/schema.sql`](supabase/schema.sql).
3. Cadastre as rádios no painel do Supabase: nome, cidade, frequência, site e URL HTTPS do stream.

```bash
flutter pub get
dart run flutter_launcher_icons
flutter run --dart-define-from-file=dart_defines.json
flutter run -d chrome --dart-define-from-file=dart_defines.json
flutter build web --pwa-strategy=none --dart-define-from-file=dart_defines.json
```

O favicon da web fica em `web/favicon.ico` e `web/favicon.png`. Os ícones de launcher do Android e do iOS saem de `assets/launcher/app_icon.png`.

A PWA só fica instalável depois do build de produção, servido em HTTPS. O `--pwa-strategy=none` evita o service worker antigo do Flutter, que hoje só se desregistra.

## Sincronização do catálogo

Ao abrir o app:

1. A lista em cache aparece na hora, se existir.
2. O app chama a API de revisão (`radio_get_catalog_revision`).
3. Se a revisão remota for igual à gravada no aparelho, nada mais é baixado.
4. Se for diferente, o app busca a lista completa, atualiza o cache e grava a nova revisão.

A única comunicação com o backend é essa leitura do catálogo. Favoritos, volume e timer de sono ficam no aparelho.

## Carro

Android Auto e CarPlay mostram templates nativos do sistema, não a UI Flutter do celular. Essa integração ainda está nas fases 5 e 6 do plano. O CarPlay exige o entitlement `com.apple.developer.carplay-audio`, pedido à Apple com antecedência.

## Web (PWA)

A versão web usa o mesmo catálogo, cache e favoritos. Depois do `flutter build web`, o site precisa de HTTPS para o navegador oferecer a instalação. Streams só em HTTP ou sem CORS podem falhar no navegador mesmo quando tocam no app nativo.

## Publicação

- Nome: **Radio RN**
- Android: `com.sgapps.radio_rn`
- iOS: `com.sgapps.radioRn`
- Sem SDK de anúncios, sem login, sem compra in-app
- Doação Pix oculta no iOS (regra 3.1.1 da App Store), como no kit

## Documentos

- [`PROJECT.md`](PROJECT.md) — produto, regras, dados e arquitetura
- [`PLAN.md`](PLAN.md) — fases de implementação
- [`radio_rn_kit/LEIA-ME.md`](radio_rn_kit/LEIA-ME.md) — integração da identidade visual
