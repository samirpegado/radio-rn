# Plano de implementação — Radio RN

Este plano segue [`PROJECT.md`](PROJECT.md). Cada fase entrega algo testável. A ordem prioriza catálogo + cache, depois player, depois carro e PWA.

Estado atual: fases 0 a 5 e o catálogo inicial já estão no app. Faltam publicação na Play Store, PWA em HTTPS e o checklist completo de streams. CarPlay e publicação iOS ficam de fora. Identificador Android: `com.sgapps.radio_rn`.

---

## Fase 0 — Fundação do app

**Objetivo:** o projeto deixa de ser o scaffold e passa a ser o Radio RN com a identidade do kit.

1. Integrar o kit (`radio_rn_kit/LEIA-ME.md`): assets, fontes Sora, tema claro/escuro, ícones, splash, launcher.
2. Copiar `FavoritesController` e `DonationScreen`.
3. Ajustar `pubspec.yaml` com as dependências do kit.
4. Trocar o `Hello World` por um `MaterialApp` com `radioRnTheme`.
5. Definir nome **Radio RN** e identificadores `com.sgapps.radio_rn` / `com.sgapps.radioRn`.
6. Declarar no AndroidManifest a query `mailto` pedida pelo kit.
7. Adicionar `.env` / `--dart-define` ao `.gitignore` se ainda não estiver coberto.
8. Conferir a PWA: `web/index.html` em português, `manifest.json` com nome Radio RN, ícones do kit, `theme-color` `#0B3A5B` e `web/sw.js` registrado.

**Pronto quando:** o app abre com splash, tema e tipografia do kit, em Android e Chrome.

**Status:** feito.

---

## Fase 1 — Supabase e contrato do catálogo

**Objetivo:** o banco consegue dizer se a lista mudou e devolver as rádios ativas.

1. Criar projeto Supabase.
2. Schema já aplicado no Supabase (`supabase/schema.sql`):
   - tabelas `radio_catalog_meta` e `radio_stations`
   - índices (`is_active`, `city`, `sort_order`)
   - trigger que incrementa `revision` em insert/update/delete de `radio_stations`
   - função `radio_get_catalog_revision()`
   - RLS: `anon` só lê meta e rádios ativas
3. Inserir 3 a 5 rádios de teste com streams HTTPS reais e estáveis.
4. Guardar o SQL versionado em `supabase/migrations/` (ou `supabase/schema.sql`).
5. Documentar URL e chave `anon` só em defines locais; nunca commitar `service_role`.

**Pronto quando:** no SQL Editor e via REST, `radio_get_catalog_revision` devolve um número e a lista traz só rádios ativas. Inserir ou desativar uma rádio sobe a revisão.

**Status:** feito.

---

## Fase 2 — Cache e sincronização

**Objetivo:** o app abre com a lista local e só baixa o catálogo quando a revisão muda.

1. Modelo `Station` (id, nome, cidade, frequência, streams, logo, site).
2. `CatalogCache` em `shared_preferences`: revisão + JSON da lista.
3. `SupabaseCatalogApi`: `fetchRevision()` via `radio_get_catalog_revision` e `fetchStations()` em `radio_stations`.
4. `CatalogRepository.sync()` com o fluxo:
   - ler cache
   - chamar revisão
   - se igual, parar
   - se diferente, baixar lista, gravar cache e revisão
   - se a rede falhar, manter cache
5. Chamar `sync()` na abertura, depois de mostrar o cache.
6. Testes unitários do repositório com API falsa:
   - revisão igual → não chama `fetchStations`
   - revisão diferente → atualiza cache
   - rede fora → permanece o cache
   - primeira instalação sem rede → lista vazia

**Pronto quando:** com cache populado, abrir o app sem mudança no banco não baixa a lista; mudar uma rádio no Supabase e reabrir atualiza o aparelho.

**Status:** feito. Testes em `test/catalog_repository_test.dart`.

---

## Fase 3 — Lista, busca, cidades e favoritos

**Objetivo:** navegar o catálogo no celular.

1. Tela inicial com marca, busca e lista.
2. Filtro por cidade (ícone `city` do kit).
3. Aba ou filtro de favoritos.
4. Item da lista: logo ou símbolo, nome, cidade, frequência, coração.
5. `FavoritesController.instance.load()` antes do `runApp`.
6. Estados: carregando (só na primeira vez sem cache), vazio, erro com retry, lista ok.
7. Pull-to-refresh opcional: mesma `sync()` da abertura.

**Pronto quando:** busca, cidade e favorito funcionam; favoritos sobrevivem ao fechar o app; rádio desativada no banco some após nova sincronização.

**Status:** feito.

---

## Fase 4 — Player de stream

**Objetivo:** ouvir a rádio ao vivo no celular, inclusive em segundo plano.

1. Integrar `just_audio`, `audio_session` (preset de música) e `audio_service`.
2. `RadioAudioHandler`: play, pause, stop, skip previous/next, volume.
3. Configurar Android (permissões, foreground service, `AudioServiceActivity`).
4. Mini player na base da lista + tela de player com os ícones do kit.
5. Anterior / próxima percorrem a lista visível (todas, favoritos ou cidade).
6. Se o stream principal falhar, tentar `stream_url_backup`.
7. Buffering, erro e botão de tentar de novo.
8. Timer de sono (15/30/45/60) usando o ícone `timer`.
9. Compartilhar nome e site da rádio.
10. Metadado ICY, se o stream enviar, atualiza o título na notificação.

**Pronto quando:** uma rádio toca, continua com a tela bloqueada, os controles da notificação funcionam e o timer pausa no tempo escolhido. Na web, o mesmo player toca no Chrome (sem exigir segundo plano nativo).

**Status:** player, mini player, timer e fallback de stream estão no app. A web toca via áudio HTML5. Falta validar segundo plano e notificação em aparelho Android.

---

## Fase 5 — Android Auto

**Objetivo:** escolher e ouvir rádio no carro Android.

1. Declarar Android Auto no manifesto (`automotive_app_desc.xml`, uso `media`).
2. No `AudioHandler`, implementar `getChildren` e `playFromMediaId`.
3. Árvore: Favoritos, Cidades, Todas.
4. Artwork: logo da rádio ou ícone do app, tamanho adequado ao carro.
5. Testar no Desktop Head Unit (DHU) do Android SDK.
6. Conferir play/pause/skip no volante e na tela Now Playing.

**Pronto quando:** no DHU (e depois em um carro ou head unit real), dá para abrir Favoritos, escolher uma rádio e controlar a reprodução.

**Status:** código integrado (`automotive_app_desc.xml`, `getChildren`, `playFromMediaId`, árvore Favoritos / Cidades / Todas). Falta validar no DHU e em um carro real.

---

## Fase 6 — CarPlay

**Status:** fora do escopo. Não haverá CarPlay nem publicação na App Store.

---

## Fase 7 — Web PWA

**Objetivo:** a versão web instalável, com o mesmo catálogo e player.

1. Garantir que lista, busca, cidades, favoritos, player, timer, compartilhar e doação funcionam no Chrome.
2. Layout em tela estreita e larga (lista + player).
3. `flutter build web --pwa-strategy=none`; o `web/sw.js` faz cache do app e permite reabrir offline depois da primeira visita.
4. Confirmar instalação: manifesto válido, ícones 192/512, `display: standalone`, service worker ativo, HTTPS.
5. Cache do catálogo e favoritos no armazenamento local do navegador; mesma checagem de revisão na abertura.
6. Checklist de streams na web: HTTPS e reprodução no navegador (CORS). Anotar rádios que só tocam no app nativo.
7. Publicar o build no GitHub Pages, em HTTPS.

**Pronto quando:** no Chrome, dá para instalar o Radio RN, abrir a lista em cache, favoritar e tocar uma rádio. Lighthouse (ou o painel Application do DevTools) reconhece a PWA.

**Status:** layout largo, `privacy.html` e PWA em `https://samirpegado.github.io/radio-rn/`. Falta o checklist de streams na web.

---

## Fase 8 — Doação, polimento e lojas

**Objetivo:** fechar o MVP para publicação.

1. Tela de doação do kit; Pix visível no Android e na web.
2. Tratar logos ausentes ou quebradas com o símbolo do app.
3. Acessibilidade: labels nos botões de play, favorito e timer.
4. Ícone 512 e recurso gráfico da Play Store já estão no kit.
5. Textos da ficha: gratuito, sem anúncios, rádios do RN, Android Auto e PWA.
6. Política de privacidade curta: sem conta; favoritos locais; o app lê o catálogo e reproduz streams de terceiros. Feito em `PRIVACY.md`, no app e em `web/privacy.html`.
7. Checklist de streams: cada rádio ativa toca em Android e, quando o stream permitir, na web.
8. Testes manuais offline, troca de rádio, favorito de rádio depois desativada.

**Pronto quando:** os critérios da seção 16 de `PROJECT.md` estão atendidos e o app pode ir para teste interno na Play Store e a PWA pode ir ao ar.

---

## Fase 9 — Catálogo real do RN

**Objetivo:** popular o banco com as emissoras, em paralelo às fases 3–8.

1. Montar planilha: nome, cidade, frequência, site, URL do stream, reserva, logo.
2. Partir dos sites oficiais; diretórios públicos só para descobrir nomes.
3. Validar cada stream fora do navegador e, quando possível, no Chrome.
4. Preferir HTTPS; anotar rádios só em HTTP (podem falhar no Android moderno e na PWA).
5. Publicar primeiro as principais de Natal, Mossoró, Parnamirim, Caicó e demais cidades com stream estável.
6. Rádio sem stream estável não entra como ativa.
7. Qualquer inclusão ou correção sobe a revisão; o app pega na próxima abertura.

**Pronto quando:** o app em cache mostra o conjunto inicial combinado, e desativar uma linha no Supabase remove a rádio na abertura seguinte.

---

## Ordem sugerida e dependências

```
Fase 0 Fundação
   └─ Fase 1 Supabase
         └─ Fase 2 Cache / revisão
               └─ Fase 3 Lista e favoritos
                     └─ Fase 4 Player
                           ├─ Fase 5 Android Auto
                           └─ Fase 7 Web PWA
                                 └─ Fase 8 Play Store e PWA
Fase 9 Catálogo real  ← pode começar depois da Fase 1
```

## Riscos

| Risco | Mitigação |
| --- | --- |
| Stream só funciona dentro do player do site | Validar a URL direta antes de ativar a rádio |
| Stream HTTP bloqueado | Exigir HTTPS ou documentar a exceção por emissora |
| Stream toca no app e falha na PWA | Checklist de CORS e HTTPS na web; a rádio pode continuar ativa no celular |
| Emissora troca o servidor | Atualizar o banco; a revisão avisa o app |
| Android Auto limita o tamanho da lista | Favoritos e cidades primeiro; lista completa em seguida |
| Logo de terceiros | Preferir arquivo enviado pela rádio ou o símbolo do app |
| Contexto `.ai/` ainda descreve outro produto | Atualizar overview, stack e requisitos quando a implementação começar |

## Fora deste plano

- Contas, anúncios, push, ranking, chat
- Painel admin próprio (o Table Editor do Supabase basta no MVP)
- Proxy de áudio
- App desktop nativo
- CarPlay e publicação na App Store
- Android Auto na PWA
