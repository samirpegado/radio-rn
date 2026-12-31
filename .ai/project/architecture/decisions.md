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
- **Decision**: Tabelas `radio_*`. Android `com.sgapps.radio_rn`. iOS `com.sgapps.radioRn`.
- **Consequences**: O catálogo deste app não colide com outros projetos no mesmo banco.
