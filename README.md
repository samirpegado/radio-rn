# Radio RN

App Flutter para ouvir, ao vivo, as rádios do Rio Grande do Norte. Gratuito, sem anúncios e sem conta. Roda no celular, no carro e na web como PWA instalável.

O catálogo (nome, cidade, frequência e URL do stream) vem do Supabase. Favoritos ficam só no aparelho ou no navegador. A reprodução usa o stream público da própria emissora, o mesmo tipo de transmissão que os sites das rádios já oferecem no navegador.

## Estado atual

O app já abre com o tema do kit, lista o catálogo do Supabase, busca, filtra por cidade, guarda favoritos e toca o stream. No Android, o Android Auto lista Favoritos, Cidades e Todas e controla o play. A especificação está em [`PROJECT.md`](PROJECT.md). O plano está em [`PLAN.md`](PLAN.md). A publicação prevista é Android e PWA. CarPlay e App Store ficam de fora.

## O que o app faz

- Lista as rádios do RN com busca e filtro por cidade
- Toca o stream ao vivo, com mini player, timer de sono e controles
- No celular, usa `audio_service` para segundo plano e notificação
- No Android Auto, lista Favoritos, Cidades e Todas e controla a reprodução
- Guarda favoritos localmente
- Consulta o Supabase ao abrir: baixa a lista de novo só se a revisão do catálogo mudou
- Funciona com o cache local quando não há rede
- Oferece a versão web como PWA: instalável, com cache do app e o mesmo catálogo
- Em tela larga, mostra a lista e o player lado a lado
- Oferece doação voluntária via Pix (Android e web) e contato por e-mail
- Publica a política de privacidade no app e em `privacy.html`

## Stack

| Camada | Tecnologia |
| --- | --- |
| App | Flutter / Dart (Android e web) |
| Áudio | `just_audio` + `audio_service` + `audio_session` no Android; áudio HTML5 na web |
| Web | PWA: `manifest.json`, `web/sw.js`, ícones do kit |
| Carro | Android Auto via `audio_service` (Favoritos, Cidades, Todas) |
| Backend | Supabase (Postgres + API REST, leitura anônima) |
| Cache e favoritos | `shared_preferences` |
| Identidade | kit em `radio_rn_kit/` (tema, fontes Sora, ícones, splash) |

## Pré-requisitos

- Flutter stable (SDK Dart `^3.14.4`)
- Android Studio (Android / Android Auto)
- Chrome ou outro navegador para a versão web / PWA
- Projeto Supabase com o schema descrito em `PROJECT.md`

## Configuração

1. A URL e a chave pública do Supabase ficam em [`lib/environment.dart`](lib/environment.dart). São chaves de cliente, com leitura anônima no RLS.
2. O schema já está no Supabase: `radio_stations`, `radio_catalog_meta` e a função `radio_get_catalog_revision`. SQL de referência em [`supabase/schema.sql`](supabase/schema.sql).
3. Cadastre as rádios no painel do Supabase: nome, cidade, frequência, site e URL HTTPS do stream.

```bash
flutter pub get
dart run flutter_launcher_icons
flutter run
flutter run -d chrome
flutter build web --pwa-strategy=none
```

O favicon da web fica em `web/favicon.ico` e `web/favicon.png`. O ícone de launcher do Android sai de `assets/launcher/app_icon.png`.

A PWA só fica instalável depois do build de produção, servido em HTTPS. O `--pwa-strategy=none` evita o service worker antigo do Flutter, que hoje só se desregistra.

## Sincronização do catálogo

Ao abrir o app:

1. A lista em cache aparece na hora, se existir.
2. O app chama a API de revisão (`radio_get_catalog_revision`).
3. Se a revisão remota for igual à gravada no aparelho, nada mais é baixado.
4. Se for diferente, o app busca a lista completa, atualiza o cache e grava a nova revisão.

A única comunicação com o backend é essa leitura do catálogo. Favoritos, volume e timer de sono ficam no aparelho.

## Carro

O Android Auto mostra templates nativos do sistema, não a UI Flutter do celular. A árvore é Favoritos, Cidades e Todas; o toque inicia o stream e a tela Now Playing controla play, pause, próxima e anterior. O teste no Desktop Head Unit e em um carro real ainda precisa ser feito neste ambiente. CarPlay fica de fora.

## Web (PWA)

A versão web usa o mesmo catálogo, cache e favoritos. Em tela larga, a lista fica à esquerda e o player à direita. Depois do `flutter build web --base-href /radio-rn/ --pwa-strategy=none`, o site precisa de HTTPS para o navegador oferecer a instalação. A publicação fica no GitHub Pages: `https://samirpegado.github.io/radio-rn/`. A política de privacidade pública fica em `https://samirpegado.github.io/radio-rn/privacy.html`. Streams só em HTTP ou sem CORS podem falhar no navegador mesmo quando tocam no app nativo.

## Publicação

- Nome: **Radio RN**
- Android: `com.sgapps.radio_rn`
- Publicação: Play Store e PWA
- Sem App Store, sem CarPlay
- Sem SDK de anúncios, sem login, sem compra in-app
- Doação Pix no Android e na web

## Documentos

- [`PROJECT.md`](PROJECT.md) — produto, regras, dados e arquitetura
- [`PLAN.md`](PLAN.md) — fases de implementação
- [`PRIVACY.md`](PRIVACY.md) — política de privacidade
- [`radio_rn_kit/LEIA-ME.md`](radio_rn_kit/LEIA-ME.md) — integração da identidade visual
