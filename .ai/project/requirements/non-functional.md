# Non-Functional Requirements

## Performance

- Abrir a lista em cache em menos de um segundo em aparelho intermediário.
- Checagem de revisão leve, sem baixar a lista inteira quando nada mudou.

## Security

- Sem conta e sem dado pessoal no servidor.
- RLS impede escrita anônima.
- Nunca commitar `service_role`.
- Sem SDK de anúncios.

## Reliability

- Catálogo utilizável offline após a primeira sincronização.
- Stream que cai mostra erro e permite nova tentativa.
- Favoritos sobrevivem ao fechamento do app.

## Accessibility

- Alvos de toque confortáveis nas ações principais.
- Contraste adequado nos temas claro e escuro do kit.

## Observability

- Sem tracking de anúncios.
- Falhas de catálogo e de stream visíveis na própria UI.
