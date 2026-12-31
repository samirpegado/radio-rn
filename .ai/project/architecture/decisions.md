# Architecture Decisions

Use this file as a lightweight ADR log.

## Template

### ADR-0001 - Title

- **Status**: proposed | accepted | superseded
- **Context**: `TODO`
- **Decision**: `TODO`
- **Consequences**: `TODO`

### ADR-0001 - ChangeNotifier em vez de Riverpod

- **Status**: accepted
- **Context**: O scaffold e o kit já usam `FavoritesController` com `ValueNotifier`. O catálogo e o player precisam de estado simples.
- **Decision**: Usar `ChangeNotifier` / `ValueNotifier`, sem Riverpod.
- **Consequences**: Menos dependências. Testes injetam `CatalogApi` falsa.

### ADR-0002 - REST HTTP no lugar de supabase_flutter

- **Status**: accepted
- **Context**: O app só lê revisão e lista. Não há auth nem realtime.
- **Decision**: Chamar o REST do Supabase com `http`.
- **Consequences**: Cliente menor. A chave pública vai em `lib/environment.dart`.

### ADR-0003 - Identidade e prefixo radio_

- **Status**: accepted
- **Context**: O banco Supabase é compartilhado. O scaffold usava `com.example.*`.
- **Decision**: Tabelas `radio_*`. Android `com.sgapps.radio_rn`.
- **Consequences**: O catálogo deste app não colide com outros projetos no mesmo banco.

### ADR-0004 - Sem CarPlay e sem publicação iOS

- **Status**: accepted
- **Context**: O produto será publicado só na Play Store e como PWA.
- **Decision**: Deixar CarPlay e a App Store fora do MVP. A pasta `ios/` pode permanecer no repositório Flutter, sem entrega na loja.
- **Consequences**: O carro fica só no Android Auto. Não há entitlement Apple nem `flutter_carplay`.

### ADR-0005 - PWA no GitHub Pages

- **Status**: accepted
- **Context**: A PWA precisa de HTTPS. O código já está no GitHub público `samirpegado/radio-rn`.
- **Decision**: Publicar o build web no GitHub Pages, com `--base-href /radio-rn/`.
- **Consequences**: A URL pública é `https://samirpegado.github.io/radio-rn/`. A política de privacidade fica em `/privacy.html`.
