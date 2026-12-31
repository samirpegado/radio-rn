# Project Overview

## Identity

- **Project name**: Radio RN
- **Internal codename**: `radio_rn`
- **Repository purpose**: App Flutter para ouvir, ao vivo, as rádios do Rio Grande do Norte, 100% grátis e sem anúncios
- **Primary team / squad**: SG Apps / Devfy
- **Primary stakeholders**: SG APPS DESENVOLVIMENTO DE SOFTWARE
- **Primary users**: Ouvintes no RN que querem um app simples para ouvir rádio no celular, no carro e na web
- **Central problem**: Apps de rádio costumam ter anúncios, cadastro ou catálogo genérico demais

## Business context

O Radio RN reproduz streams públicos das emissoras do RN. O catálogo vem do Supabase. Favoritos ficam só no aparelho. A especificação completa está em `PROJECT.md`. Doação via Pix é voluntária e não libera recursos.

<!-- BEGIN: AUTO-SUMMARY -->
Resumo inferido automaticamente a partir do repositório:

- Variante detectada: `flutter-app`
- Diretórios principais: `android/`, `assets/`, `ios/`, `lib/`, `radio_rn_kit/`, `supabase/`, `web/`
- Arquivos principais: `PROJECT.md`, `PLAN.md`, `README.md`, `pubspec.yaml`
<!-- END: AUTO-SUMMARY -->

## Core flows

- Abrir o app, ver a lista em cache e sincronizar o catálogo só se a revisão mudou
- Buscar, filtrar por cidade, favoritar e tocar uma rádio
- Ouvir ao vivo com mini player, timer de sono e controles de reprodução
- No Android Auto, escolher Favoritos, Cidades ou Todas e controlar o play
- Doar via Pix sem desbloquear nada

## Out of scope

- Anúncios, conta de usuário, assinatura e compra in-app
- Sincronizar favoritos na nuvem
- App desktop nativo
- CarPlay e publicação na App Store
- Android Auto na PWA
