# PDF Free — especificação do produto

Documento de referência para implementar o app. Fontes: pedido do produto, `LEIA-ME.md`, kit visual em `claude_design/`, código em `lib/` e `assets/`.

## 1. O que é

**PDF Free** é um leitor e editor simples de PDF para **Android**.

O app existe porque a Play Store está cheia de leitores de PDF que pedem conta, cobram assinatura ou enchem a tela de anúncios. O PDF Free faz o essencial — abrir, ler, marcar e salvar — **100% grátis**, **sem anúncios** e **sem login**.

Tagline da identidade: **Abra, leia, marque. Sem anúncios.**

Nome interno do repositório: `pdf_free`.  
Nomes de produto: **PDF Free** (inglês) e **PDF Livre** (português). Os dois entram na interface, no launcher e na Play Store, conforme o idioma.

## 2. Princípios

1. **Grátis de verdade.** Todos os recursos do app ficam disponíveis sem pagamento, sem trial e sem conta.
2. **Zero anúncios.** Nenhum SDK de ads, banner, interstitial ou “assista para desbloquear”.
3. **Sem conta.** O usuário abre o app e usa. Nada de cadastro, nuvem obrigatória ou sincronização.
4. **Arquivos no aparelho.** PDFs são lidos e gravados localmente. O app não envia documentos para servidor.
5. **Doação voluntária.** Pix e contato existem para apoiar o projeto. Doar **não libera** nenhum recurso (regra da Play Store e do próprio produto).
6. **Simples.** Leitor/editor direto, sem suíte de escritório, OCR pesado ou colaboração em tempo real.
7. **Privacidade.** Sem tracking de anúncios. Preferências ficam no aparelho.

## 3. Público

Pessoas no Android que precisam abrir um PDF no celular — contrato, apostila, comprovante, boleto — e marcar ou assinar sem criar conta e sem ver propaganda.

Uso típico:

- abrir um PDF recebido no WhatsApp, e-mail ou gerenciador de arquivos;
- continuar a leitura de onde parou;
- grifar, desenhar, escrever ou assinar;
- salvar e compartilhar o arquivo.

## 4. Plataforma e distribuição

| Item | Decisão |
| --- | --- |
| Plataforma alvo | Android (Play Store) |
| Stack | Flutter / Dart |
| Conta de usuário | Não |
| Anúncios | Não |
| Pagamento in-app | Não |
| Monetização | Doação voluntária via Pix + contato comercial |
| Idiomas | Português (BR) e inglês |
| Nome em inglês | PDF Free |
| Nome em português | PDF Livre |
| `applicationId` | `com.sgapps.pdf_free` |
| State management | Riverpod (`flutter_riverpod`) |
| Pacote de PDF | `pdfrx` |
| iOS | Fora do escopo atual. O kit já prevê ocultar Pix no iOS (regra 3.1.1), mas o repositório hoje só tem Android |

## 5. Estado atual do repositório

O app Flutter Android está implementado:

- kit de identidade ligado ao `pubspec.yaml`, ícone e splash;
- Início, Leitor/editor, Páginas, Ajustes e Doação;
- recentes, favoritos, última página e busca;
- abrir PDF pelo seletor e por intent “Abrir com”;
- grifar, sublinhar, desenhar, texto, assinatura, borracha, desfazer/refazer;
- girar e excluir página, salvar, compartilhar e imprimir;
- Riverpod, `pdfrx` e gravação de anotações com `paperlet`.

Os arquivos abertos são copiados para a pasta interna do app antes da leitura e da edição.

## 6. Telas

Referência visual: `claude_design/` (viewport 390×844).

### 6.1 Início

- Título **PDF Livre** em português e **PDF Free** em inglês.
- Ícone de coração → Doação.
- Ícone de engrenagem → Ajustes.
- Campo **Buscar arquivos**.
- Lista **Recentes**: miniatura, nome, página atual / total, quando foi aberto.
- Botão flutuante **Abrir PDF**.
- Estado vazio quando ainda não há recentes.

### 6.2 Leitor / editor

- Nome do arquivo no topo.
- Página do PDF em área de leitura, com zoom e rolagem.
- Indicador **página atual de total**.
- Barra inferior com as ações principais do mockup:
  - **Grifar** (amarelo `#FFD44A`);
  - **Desenhar**;
  - **Texto**;
  - **Assinar**;
  - **Páginas**.
- O kit de ícones também prevê: sublinhar, borracha, desfazer, refazer, favorito, marcador, modo noite, compartilhar, salvar, imprimir, girar página, excluir página, buscar no documento.
- Tema escuro no mockup do leitor; o app deve respeitar o tema do sistema e o modo noite.

### 6.3 Ajustes

Já implementada em `lib/screens/settings_screen.dart`:

- idioma: Português (BR) / English;
- atalho para Doação.

Pode ganhar depois: tema (sistema / claro / escuro) e limpar recentes.

### 6.4 Doação

Já implementada em `lib/screens/donation_screen.dart`:

- texto de apoio, sem anúncios;
- chave Pix (CNPJ) `64.320.778/0001-60`;
- favorecido `SG APPS DESENVOLVIMENTO DE SOFTWARE`;
- copiar chave;
- aviso: doação voluntária, não libera recurso;
- contato `sgapps@gmail.com` para software sob medida.

No Android o Pix aparece. A doação nunca desbloqueia função.

## 7. Funcionalidades

### 7.1 MVP (obrigatório para o primeiro uso real)

**Abrir e ler**

- Abrir PDF pelo seletor de arquivos do Android.
- Abrir PDF quando outro app dispara “Abrir com” / compartilhar para o PDF Free / PDF Livre.
- Renderizar páginas com boa qualidade, zoom por pinça e rolagem contínua.
- Ir para página, ver miniaturas e lembrar a última página lida.
- Buscar texto no documento, quando o PDF tiver texto extraível.
- Modo leitura confortável em tema claro e escuro.

**Organizar**

- Lista de recentes com progresso.
- Busca nos recentes pelo nome do arquivo.
- Favoritar um arquivo recente.
- Remover item da lista de recentes (não apaga o arquivo original, salvo ação explícita).

**Editar de forma simples**

- Grifar texto.
- Sublinhar.
- Desenho livre.
- Caixa de texto sobre a página.
- Assinatura manuscrita (desenhar e posicionar).
- Borracha para anotações feitas no app.
- Desfazer / refazer.
- Girar página. Entra no primeiro release.
- Excluir página, com confirmação. Entra no primeiro release.
- Salvar alterações no arquivo ou como cópia.
- Compartilhar o PDF.
- Imprimir.

**Sistema**

- Permissões mínimas: acesso ao arquivo escolhido pelo usuário (Storage Access Framework). Evitar permissão ampla de armazenamento quando o seletor bastar.
- Funcionar offline.
- Não pedir login.
- Não exibir anúncio em nenhum fluxo.

### 7.2 Fora do MVP

Deixar para depois, se o produto continuar simples:

- OCR de PDF escaneado;
- conversão PDF ↔ Word/imagem;
- juntar/dividir vários PDFs como ferramenta isolada;
- formulários PDF avançados e certificados digitais;
- nuvem, sync, colaboração;
- conta, assinatura, compra in-app;
- versão iOS / web / desktop.

## 8. Identidade visual

Seguir o kit. Não reinventar cores, fonte ou ícones.

| Token | Valor | Uso |
| --- | --- | --- |
| Verde | `#0F7A5A` | marca e ações |
| Tinta | `#14201C` | texto |
| Marca-texto | `#FFD44A` | grifo e destaque — **nunca** texto sobre fundo claro |
| Menta | `#D5EDE3` | seleção |
| Papel | `#F6F7F2` | fundo claro |
| Fundo escuro | `#101613` | tema escuro / leitor |

- Fonte: **Manrope** (Regular, SemiBold 600, ExtraBold 800), licença OFL em `assets/fonts/OFL.txt`.
- Ícones: traço 1,8 em grade 24, em `assets/icons/`, via `PdfFreeIcon`.
- Logos: `assets/brand/` (`PDF Free` e `PDF Livre`, claro/escuro). Texto já em curvas.
- Ícone e splash: `assets/launcher/`.
- Tema: `pdfFreeTheme(pdfFreeLight)` e `pdfFreeTheme(pdfFreeDark)`.

No `MaterialApp`, usar `PdfFreeApp` de `lib/app.dart`. Idioma escolhido fica salvo.

## 9. Idioma

- Padrão: idioma do aparelho; português → `pt-BR`; qualquer outro → inglês.
- Troca manual em Ajustes, persistida com `shared_preferences`.
- Nome visível: **PDF Livre** em `pt-BR` e **PDF Free** em inglês (título da tela inicial, `MaterialApp.title`, label do launcher e ficha da Play Store).
- Textos de doação e demais strings seguem o mesmo idioma. Hoje os ARBs ainda dizem “PDF Free” em português; isso deve ser alinhado na implementação.
- Novos textos de UI entram em `lib/l10n/app_pt.arb` e `app_en.arb`. Não hardcodar string de interface.

## 10. Arquitetura sugerida

Manter Flutter, widgets pequenos e lógica fora da UI.

```
lib/
  main.dart                 # binding, locale, runApp
  app.dart                  # MaterialApp já existente
  locale_controller.dart
  theme/
  l10n/
  screens/                  # início, leitor, ajustes, doação
  features/ ou services/    # PDF, recentes, arquivos, anotações
```

Separação mínima:

- **UI**: telas e widgets.
- **Domínio**: documento aberto, página atual, ferramentas de anotação, recentes.
- **Dados**: leitura/gravação de PDF, storage local de preferências e histórico.

State management: **Riverpod** (`flutter_riverpod`). Foi escolhido no lugar de Provider porque o leitor depende de estado assíncrono (abrir PDF, recentes, salvar) e de testes fora da árvore de widgets. O `LocaleController` atual pode continuar com `ValueNotifier` até ser migrado.

Biblioteca de PDF: **`pdfrx`**. No pub.dev, em 25/12/2026, é o pacote de visualização/edição com nota máxima (160/160), licença MIT, uso offline e APIs para renderizar, anotar, girar e excluir páginas. `flutter_pdfview` também tem 160/160 e mais likes, mas é leitor. Syncfusion tem mais likes e licença comercial, inadequada para um app 100% grátis sem restrição de licença.

## 11. Android

Obrigatório na implementação:

- `applicationId` e `namespace`: `com.sgapps.pdf_free`;
- label do app: **PDF Livre** em português e **PDF Free** nos demais idiomas (hoje está `pdf_free`);
- intent de launcher já existe;
- intent para abrir `application/pdf` (VIEW / SEND), para o app aparecer em “Abrir com”;
- `<queries>` de `mailto` / `SENDTO`, como pede `LEIA-ME.md`;
- ícone adaptativo e splash do kit (`flutter_launcher_icons`, `flutter_native_splash`);
- `minSdk` compatível com o Flutter atual e com `pdfrx` (o pacote pede Flutter 3.50 / Dart 3.14 ou superior).

A assinatura de release usa `android/key.properties` e o keystore de upload fora do repositório. Sem esse arquivo, o build local ainda cai na chave de debug.

## 12. Privacidade e Play Store

- Sem SDK de anúncios, analytics de ads ou login social.
- PDFs não saem do aparelho, exceto quando o usuário compartilha ou imprime.
- Doação via Pix é externa ao app (copiar chave). Não usar Play Billing para “doar e liberar”.
- Política de privacidade simples: dados locais, sem conta, sem venda de dados. O texto está em `PRIVACY.md`.
- Permissões declaradas só as necessárias para abrir, salvar, compartilhar e imprimir.

## 13. Qualidade

- Abrir um PDF comum de algumas dezenas de páginas sem travar a UI.
- Recentes e última página sobrevivem a fechar o app.
- Falha ao abrir arquivo corrompido mostra erro claro, sem crash.
- Alvos de toque confortáveis (ações principais ≥ 48 dp, como no mockup).
- Contraste adequado nos dois temas. Amarelo só como marca-texto.
- Testes: widget das telas principais e testes da lógica de recentes/progresso. Ainda não há pasta `test/`.

## 14. Ordem de implementação

1. Integrar o kit (`LEIA-ME.md`): `pubspec.yaml`, assets, l10n, ícones, splash, `main.dart` → `PdfFreeApp`.
2. Trocar o Hello World pela tela Início (mesmo vazia).
3. Abrir PDF pelo seletor e renderizar no leitor.
4. Recentes + última página.
5. Intent “Abrir com” PDF.
6. Ferramentas de marcação: grifar, desenhar, texto, assinatura, desfazer.
7. Páginas: miniaturas, girar, excluir. Obrigatório no primeiro release.
8. Salvar, compartilhar, imprimir.
9. Busca, favoritos, modo noite.
10. Ajustes de publicação: nomes PDF Free / PDF Livre, ícone, privacidade, assinatura.

## 15. Critério de pronto do produto

O PDF Free está pronto para uso quando uma pessoa no Android consegue:

1. instalar e abrir o app **sem conta**;
2. abrir um PDF **sem ver anúncio**;
3. ler, buscar e continuar da última página;
4. grifar, desenhar, escrever ou assinar;
5. salvar e compartilhar;
6. usar tudo isso **sem pagar**.

Doação e contato podem existir, desde que o app continue inteiro sem eles.

## 16. Decisões fechadas

1. `applicationId`: `com.sgapps.pdf_free`.
2. Nomes: **PDF Free** e **PDF Livre**, conforme o idioma.
3. State management: Riverpod (`flutter_riverpod`).
4. Pacote de PDF: `pdfrx`.
5. O primeiro release inclui girar e excluir página.
