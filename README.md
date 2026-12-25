# PDF Free / PDF Livre

Leitor e editor simples de PDF para Android. **100% grátis**, **sem anúncios** e **sem conta**.

Abra, leia, marque. Sem anúncios.

Em português o app se chama **PDF Livre**. Em inglês, **PDF Free**.

## Por que existe

A Play Store tem muitos leitores de PDF que pedem login, cobram assinatura ou enchem a tela de propaganda. Este projeto faz o essencial no aparelho: abrir o arquivo, ler, marcar e salvar.

## O que o app faz

- Abrir PDF pelo seletor de arquivos ou por “Abrir com”
- Ler com zoom, rolagem e última página lembrada
- Listar recentes, buscar e favoritar
- Grifar, sublinhar, desenhar, escrever e assinar
- Girar e excluir página
- Salvar, compartilhar e imprimir
- Trocar idioma entre português (BR) e inglês
- Receber doação voluntária via Pix, sem liberar nenhum recurso

Doação e contato comercial existem para apoiar o projeto. O app continua inteiro sem eles.

## O que fica de fora

- Anúncios, login, assinatura e compra in-app
- Envio de PDFs para servidor
- OCR, conversão de formatos e suíte de escritório
- iOS, web e desktop neste momento

## Stack

| Item | Valor |
| --- | --- |
| App | Flutter / Dart |
| Plataforma | Android |
| `applicationId` | `com.sgapps.pdf_free` |
| Estado | Riverpod (`flutter_riverpod`) |
| PDF | `pdfrx` |
| Idiomas | `pt-BR` e `en` |

A especificação completa está em [`PROJECT.md`](PROJECT.md). O kit visual está em [`LEIA-ME.md`](LEIA-ME.md) e nos mockups de [`claude_design/`](claude_design/).

## Como rodar

Requisitos: Flutter stable 3.50 ou superior, Dart 3.14 ou superior, Android SDK.

```bash
flutter pub get
flutter run
```

Para gerar o AAB de publicação, `android/key.properties` precisa apontar para o keystore de upload. Esse arquivo e o `.jks` ficam fora do Git.

## Estrutura

```
lib/              código do app
assets/           marca, ícones, fontes e launcher
android/          projeto nativo Android
claude_design/    mockups das telas
PROJECT.md        especificação do produto
LEIA-ME.md        kit de identidade
```

## Privacidade

Os PDFs ficam no aparelho. O app não pede conta e não usa SDK de anúncios. Compartilhar ou imprimir só acontece quando a pessoa inicia essa ação.

A política completa está em [`PRIVACY.md`](PRIVACY.md).

## Contato

SG APPS DESENVOLVIMENTO DE SOFTWARE  
`sgapps@gmail.com`
