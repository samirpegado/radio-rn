# Radio RN — especificação do produto

## 1. Visão

O Radio RN é um aplicativo para celular e para o navegador que reproduz, via streaming, as rádios do Rio Grande do Norte. A pessoa escolhe uma emissora e ouve a transmissão ao vivo, no telefone, no carro ou na versão web instalável (PWA).

Existem vários apps e sites com essa proposta. A maior parte das emissoras já tem um site com player web. O Radio RN usa essa mesma infraestrutura: o catálogo guarda a URL pública do stream de cada rádio, e o app reproduz esse stream diretamente.

O produto é **100% gratuito e sem anúncios**. Não há login, assinatura nem compra in-app. Doação via Pix é voluntária e não libera recurso nenhum.

## 2. Público e problema

- **Quem usa:** ouvintes no RN (e quem acompanha rádios do estado) que querem um app simples, sem propaganda, para ouvir no dia a dia, no carro e no navegador.
- **Problema:** apps de rádio costumam ter anúncios, cadastro ou catálogo genérico demais. Os sites das emissoras funcionam no navegador, mas não oferecem favoritos locais, segundo plano estável, instalação como app nem Android Auto / CarPlay de forma unificada.
- **Proposta:** um catálogo só do RN, fácil de manter, player estável, PWA instalável e integração com o carro.

## 3. Princípios

1. Gratuito e sem anúncios em todas as plataformas.
2. Sem conta de usuário.
3. Favoritos e preferências só no aparelho.
4. A única conversa com o servidor é ler o catálogo de rádios.
5. Cache local: o app abre e toca mesmo sem rede, se já houver lista gravada.
6. Ao abrir, pergunta só se o catálogo mudou; baixa a lista completa apenas quando a revisão for diferente.
7. Incluir e remover rádio é operação no banco, sem publicar nova versão do app.
8. No carro, a interface segue os templates do Android Auto e do CarPlay.
9. A versão web é um PWA: instalável, com ícone próprio, cache do app e funcionamento offline do catálogo já baixado.

## 4. Escopo do MVP

### Incluído

- Lista de rádios ativas do RN
- Busca por nome
- Filtro por cidade
- Favoritos locais
- Player ao vivo: play, pause, stop, anterior, próxima, volume
- Reprodução em segundo plano, notificação e tela bloqueada
- Timer de sono
- Compartilhar a rádio (nome + site, quando houver)
- Mini player persistente
- Temas claro e escuro do kit
- Tela de doação do kit
- Sincronização do catálogo com revisão + cache
- Android Auto e CarPlay: navegar favoritos / cidades / lista e controlar o play
- Versão web como PWA: lista, busca, cidades, favoritos, player, doação, instalação na tela inicial e cache do app

### Fora do MVP

- Anúncios, analytics de propaganda, paywall
- Login, perfil, sincronizar favoritos na nuvem
- Comentários, chat, programação completa da grade
- Gravar a transmissão
- Podcasts e programas sob demanda
- Now playing editorial (nome da música) como dependência do backend — se o stream enviar metadado ICY, o player pode exibir; o catálogo não precisa disso
- App desktop nativo
- Android Auto e CarPlay na versão web
- Proxy ou retransmissão própria do áudio (o aparelho ou o navegador conecta no stream da emissora)

## 5. Experiência no celular

### Abertura

1. Splash do kit (`#FFF7EA` / `#0A1622`).
2. Carrega favoritos e o cache do catálogo.
3. Mostra a lista imediatamente se o cache existir.
4. Em paralelo, consulta a revisão remota e atualiza só se necessário.
5. Sem cache e sem rede: estado vazio com “Tentar de novo”.

### Início

- Cabeçalho com a marca Radio RN
- Campo de busca
- Atalhos: Todas, Favoritos, Cidades
- Lista: logo (ou símbolo do app), nome, cidade, frequência
- Toque na rádio inicia o stream
- Coração marca ou desmarca favorito

### Player

- Nome, cidade e frequência
- Play / pause / stop
- Anterior e próxima na lista atual (todas, favoritos ou cidade filtrada)
- Volume
- Timer de sono (15 / 30 / 45 / 60 min e desligar)
- Compartilhar
- Estado de buffering e erro com nova tentativa

### Doação

Reutilizar `DonationScreen` do kit. Pix visível no Android e oculto no iOS. A doação não altera o app.

## 6. Experiência no carro

Android Auto e CarPlay **não** exibem a UI Flutter. O sistema desenha listas e a tela Now Playing. O app entrega dados e comandos.

Árvore rasa, adequada para dirigir:

1. Favoritos
2. Cidades
3. Todas as rádios

Regras:

- Poucos níveis (raiz → pasta → rádio)
- Itens essenciais primeiro (favoritos)
- Artwork leve (logo da rádio ou ícone do app)
- Play, pause, próxima e anterior no volante / tela do carro
- Sem busca por texto no carro no MVP

O mesmo `AudioHandler` atende celular, notificação, Android Auto e CarPlay. Na web, o player usa o áudio do navegador; os templates de carro ficam só nos apps nativos.

## 6.1 Experiência na web (PWA)

A versão web é o mesmo app Flutter, publicado em HTTPS e instalável como PWA.

Requisitos:

- Manifesto com nome **Radio RN**, ícones 192 e 512, cores do kit e `display: standalone`
- Service worker próprio (`web/sw.js`): o app abre a partir do cache depois da primeira visita. O service worker padrão do Flutter está descontinuado e não entra no build (`--pwa-strategy=none`)
- Instalação pela opção do navegador (“Adicionar à tela inicial” / “Instalar app”)
- Catálogo, favoritos e revisão no armazenamento local do navegador, no mesmo fluxo de revisão + cache
- Lista, busca, cidades, favoritos, player, timer de sono, compartilhar e doação
- Layout usável em celular e em tela larga (lista + player)
- HTTPS obrigatório; stream HTTP da emissora pode ser bloqueado pelo navegador (conteúdo misto)
- Stream precisa permitir reprodução no navegador (CORS / tipo de mídia). Se a URL só toca no app nativo, a rádio pode ficar ativa no celular e falhar na web — isso entra no checklist de streams

Limites aceitos no MVP web:

- Segundo plano e tela bloqueada dependem do navegador; não há garantia igual à do app nativo
- Sem Android Auto e sem CarPlay
- Sem notificação nativa de mídia equivalente à do celular

A hospedagem da PWA (Firebase Hosting, Cloudflare Pages, GitHub Pages ou equivalente) fica para a implementação; o build é `flutter build web`.

## 7. Catálogo e origem dos streams

Cada rádio no banco representa uma emissora real. Campos mínimos: nome, cidade, frequência, site e URL do stream.

Como obter o stream:

1. Abrir o site oficial da rádio (ou o player que ela publica).
2. Identificar a URL pública de áudio (Icecast, SHOUTcast, HLS ou equivalente).
3. Preferir HTTPS.
4. Guardar um stream reserva quando a emissora oferecer.
5. Validar se o endereço toca fora do navegador (muitos players web só encapsulam essa URL).

O app **não** raspa o HTML do site na hora de tocar. A URL fica no banco. Se a rádio mudar o servidor, atualiza-se o registro e a revisão do catálogo sobe; os aparelhos baixam a lista nova na próxima abertura.

Fontes auxiliares para descobrir emissoras (diretórios públicos, cadastro de radiodifusão) servem só para montar a lista inicial. A URL de reprodução deve ser a da própria rádio ou do provedor que ela usa.

Rádio sem stream estável fica `is_active = false` e some do app na próxima sincronização.

## 8. Backend (Supabase)

O Supabase guarda apenas o catálogo. Não há tabela de usuários, favoritos nem histórico de escuta.

### 8.1 Tabelas

O banco é compartilhado com outros projetos. As tabelas deste app usam o prefixo `radio_`.

`radio_catalog_meta` — uma linha com a revisão do catálogo.

| Coluna | Tipo | Notas |
| --- | --- | --- |
| `id` | `int` | Sempre `1` |
| `revision` | `bigint` | Sobe a cada mudança relevante |
| `updated_at` | `timestamptz` | Última alteração |

`radio_stations` — rádios.

| Coluna | Tipo | Notas |
| --- | --- | --- |
| `id` | `uuid` | Identificador estável (favoritos usam este id) |
| `slug` | `text` | Único, legível |
| `name` | `text` | Nome de exibição |
| `city` | `text` | Município |
| `frequency` | `text` | Ex.: `104.7 FM` |
| `band` | `text` | `FM`, `AM` ou `WEB` |
| `stream_url` | `text` | URL principal, HTTPS |
| `stream_url_backup` | `text` | Opcional |
| `website_url` | `text` | Site da emissora |
| `logo_url` | `text` | URL pública da logo |
| `genre` | `text` | Opcional |
| `is_active` | `boolean` | `false` remove do app |
| `sort_order` | `int` | Ordem manual |
| `updated_at` | `timestamptz` | Atualizado por trigger |

### 8.2 Revisão automática

Triggers em `radio_stations` (insert, update, delete) incrementam `radio_catalog_meta.revision` e atualizam `updated_at`. Assim, incluir, editar, desativar ou apagar uma rádio no painel já sinaliza mudança para o app.

### 8.3 API

Leitura anônima, sem login.

**Revisão** — chamada sempre que o app abre:

```http
POST /rest/v1/rpc/radio_get_catalog_revision
```

Resposta: um número (`bigint`). Função `STABLE`, `SECURITY INVOKER`, executável pelo papel `anon`.

**Lista** — só quando a revisão remota for diferente da local:

```http
GET /rest/v1/radio_stations?is_active=eq.true&order=sort_order.asc,name.asc
```

O cliente usa a chave `anon`. RLS:

- `anon` pode `SELECT` em `radio_catalog_meta`
- `anon` pode `SELECT` em `radio_stations` onde `is_active = true`
- `anon` não pode inserir, atualizar nem apagar
- escrita só pelo painel / service role

A chave `anon` / publishable pode ir no app, em `lib/environment.dart` (é pública por desenho do Supabase). A `service_role` nunca entra no aplicativo.

### 8.4 Manutenção

Incluir rádio: inserir linha com stream válido e `is_active = true`.

Remover do app: `is_active = false` (favoritos antigos daquele id simplesmente deixam de aparecer).

Corrigir stream: atualizar `stream_url`. A revisão sobe e os aparelhos atualizam o cache.

## 9. Cache e sincronização

Gravar no aparelho:

- `catalog_revision` (inteiro)
- JSON da última lista baixada
- instante da última sincronização bem-sucedida

Fluxo ao abrir (e ao voltar do segundo plano se a última checagem tiver mais de algumas horas — opcional depois do MVP):

```
ler cache → mostrar lista
chamar radio_get_catalog_revision
  se falhar a rede → manter cache
  se revisão igual → fim
  se revisão diferente → GET radio_stations → substituir cache → gravar revisão
```

Primeira instalação sem rede: lista vazia até haver conexão.

O player usa a URL que está no cache. Se o stream falhar, tenta `stream_url_backup` quando existir.

Favoritos: conjunto de `id` em `shared_preferences`, via `FavoritesController` do kit. Sem envio ao servidor.

## 10. Arquitetura do app

```
UI Flutter (lista, player, doação)
        │
        ▼
Estado (lista, favoritos, player)
        │
        ├── CatalogRepository  → cache local + Supabase
        ├── FavoritesController → shared_preferences
        └── RadioAudioHandler  → just_audio
                 │
                 ├── notificação / tela bloqueada (Android / iOS)
                 ├── Android Auto (MediaBrowser)
                 ├── CarPlay (templates + Now Playing)
                 └── Web PWA (áudio do navegador + service worker)
```

Pastas previstas:

```
lib/
  main.dart
  app.dart
  theme/                 # kit
  features/
    stations/            # lista, busca, cidade
    player/              # mini player e tela cheia
    favorites/
    donation/            # kit
    sleep_timer/
    car/                 # árvore Android Auto / CarPlay
  data/
    catalog_repository.dart
    catalog_cache.dart
    supabase_catalog_api.dart
    models/station.dart
  audio/
    radio_audio_handler.dart
```

O kit já traz tema, ícones, favoritos e doação. O scaffold atual ainda não integrou esse kit.

Identificadores propostos:

- Nome: Radio RN
- Android: `com.sgapps.radio_rn`
- iOS: `com.sgapps.radioRn`

## 11. Pacotes previstos

| Pacote | Uso |
| --- | --- |
| `just_audio` | Streams Icecast / SHOUTcast / HLS |
| `audio_service` | Segundo plano, notificação, Android Auto |
| `audio_session` | Foco de áudio (ligação, outro app) |
| `supabase_flutter` | Revisão e lista |
| `shared_preferences` | Cache, favoritos, revisão |
| `flutter_svg` | Ícones do kit |
| `url_launcher` | E-mail e site da rádio |
| `share_plus` | Compartilhar |
| `flutter_carplay` | Templates CarPlay (e ponte com o handler) |
| `flutter_launcher_icons` / `flutter_native_splash` | Kit |

Versões de referência no momento desta especificação: `just_audio` 0.10.6, `audio_service` 0.18.19, `supabase_flutter` 2.18.6, `flutter_carplay` 1.7.1. Na implementação, usar a estável atual de cada pacote.

## 12. Permissões e plataforma

**Android:** `INTERNET`, `WAKE_LOCK`, `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_MEDIA_PLAYBACK`. Activity do `audio_service`. Meta-data de Android Auto (`automotive_app_desc` com uso `media`). Queries `mailto` para o contato do kit.

**iOS:** `UIBackgroundModes` = `audio`. Entitlement CarPlay de áudio. ATS: streams HTTPS.

**Web / PWA:** HTTPS, `manifest.json`, service worker gerado no `flutter build web`, ícones e `theme-color` do kit. O navegador precisa alcançar o Supabase e o stream da rádio.

**Rede:** o aparelho ou o navegador baixa o catálogo no Supabase e o áudio no servidor da rádio. Sem intermediário de mídia nosso.

## 13. Requisitos não funcionais

- Abrir a lista em cache em menos de um segundo em aparelho intermediário
- Checagem de revisão leve (um número, sem a lista inteira)
- Sem crash quando o stream cai; mensagem e retry
- Contraste dos temas do kit; alvos de toque confortáveis
- Sem SDK de anúncios e sem tracking de propaganda
- Catálogo utilizável offline após a primeira sincronização
- PWA instalável e reabrível a partir do cache do app
- Textos da UI em português

## 14. Segurança e privacidade

- Sem conta e sem dado pessoal no servidor
- Favoritos não saem do aparelho
- RLS impede escrita anônima
- Segredos de serviço fora do app e fora do git
- HTTPS no Supabase e, sempre que possível, nos streams
- Logs sem chave `service_role`

## 15. Identidade visual

Kit em `radio_rn_kit/`:

- Cores: azul `#0B3A5B`, laranja `#FF9F1C`, terracota `#C2401F`, areia `#FFF7EA`, noite `#0A1622`
- Fonte Sora (OFL)
- Ícones: play, pause, stop, previous, next, heart, radio, search, city, timer, volume, share, donate
- Doação: Pix CNPJ `64.320.778/0001-60`, contato `sgapps@gmail.com`

## 16. Critérios de pronto do MVP

- Lista de rádios do RN vinda do Supabase, com cache
- Abrir o app consulta a revisão e só baixa a lista se mudou
- Favoritos persistem depois de fechar o app
- Stream toca com tela bloqueada
- Android Auto lista e toca rádios
- CarPlay lista e toca rádios (após entitlement)
- Versão web publicada em HTTPS, instalável como PWA, com lista, favoritos, player e cache
- Sem anúncios e sem login
- Incluir ou desativar uma rádio no banco reflete no app na abertura seguinte, sem update da loja

## 17. Decisões em aberto

Estas escolhas podem ser confirmadas na implementação, sem bloquear o plano:

- `applicationId` final (`com.sgapps.radio_rn` proposto)
- Lista inicial de emissoras e quem valida cada stream
- Hospedagem das logos (Storage do Supabase ou URL da própria rádio)
- Se a checagem de revisão também ocorre ao voltar do segundo plano
- Hospedagem da PWA (Firebase Hosting, Cloudflare Pages ou equivalente)
- Domínio público da versão web
