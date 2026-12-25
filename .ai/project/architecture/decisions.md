# Architecture Decisions

Use this file as a lightweight ADR log.

## Template

### ADR-0001 - Title

- **Status**: proposed | accepted | superseded
- **Context**: `TODO`
- **Decision**: `TODO`
- **Consequences**: `TODO`

### ADR-0001 - Riverpod para estado do app

- **Status**: accepted
- **Context**: O PDF Free precisa de estado assíncrono para abrir, anotar e salvar documentos, além de recentes locais. Provider e Riverpod eram aceitáveis.
- **Decision**: Usar Riverpod (`flutter_riverpod`).
- **Consequences**: Providers ficam testáveis fora da UI. `LocaleController` pode migrar depois.

### ADR-0002 - pdfrx para leitura e edição de PDF

- **Status**: accepted
- **Context**: O app precisa ler, anotar, girar e excluir páginas, com licença compatível com distribuição 100% grátis.
- **Decision**: Usar `pdfrx` (MIT, 160/160 no pub.dev em 25/12/2026).
- **Consequences**: O projeto precisa de Flutter 3.50+ para esse pacote. Syncfusion ficou de fora por licença comercial. `flutter_pdfview` ficou de fora por ser focado em leitura.

### ADR-0003 - Identidade Android e nomes localizados

- **Status**: accepted
- **Context**: O scaffold usava `com.example.pdf_free`. O produto tem marca em inglês e português.
- **Decision**: `applicationId` `com.sgapps.pdf_free`. Nome **PDF Free** em inglês e **PDF Livre** em português.
- **Consequences**: Label do launcher, título e ficha da Play Store seguem o idioma.
