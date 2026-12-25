# Project Overview

## Identity

- **Project name**: PDF Free / PDF Livre
- **Internal codename**: `pdf_free`
- **Repository purpose**: App Android Flutter para ler e editar PDF de forma simples, 100% grátis e sem anúncios
- **Primary team / squad**: SG Apps / Devfy
- **Primary stakeholders**: SG APPS DESENVOLVIMENTO DE SOFTWARE
- **Primary users**: Pessoas no Android que precisam abrir, ler e marcar PDFs no celular
- **Central problem**: Leitores de PDF na Play Store costumam exigir conta, assinatura ou exibir muitos anúncios

## Business context

O PDF Free é um leitor/editor simples de PDF para Android. O produto é 100% gratuito, sem login e sem propaganda. A especificação completa está em `PROJECT.md`. Doação via Pix é voluntária e não libera recursos.

<!-- BEGIN: AUTO-SUMMARY -->
Resumo inferido automaticamente a partir do repositório:

- Variante detectada: `flutter-app`
- Diretórios principais: `.agents/`, `.ai/`, `.cursor/`, `.docs/`, `.github/`, `.kiro/`, `.vscode/`, `android/`
- Arquivos principais: `.flutter-plugins-dependencies`, `.gitignore`, `.metadata`, `AGENTS.md`, `analysis_options.yaml`, `CLAUDE.md`, `GEMINI.md`, `l10n.yaml`
<!-- END: AUTO-SUMMARY -->

## Core flows

- Abrir um PDF pelo seletor ou por “Abrir com” e ler no aparelho
- Continuar da última página a partir dos recentes
- Marcar o PDF (grifar, desenhar, texto, assinatura), salvar e compartilhar
- Trocar idioma e, se quiser, doar via Pix sem desbloquear nada

## Out of scope

- Anúncios, conta de usuário, assinatura e compra in-app
- Envio de PDFs para servidor ou nuvem obrigatória
- OCR, conversão de formatos e suíte de escritório no MVP
- iOS, web e desktop no escopo atual
