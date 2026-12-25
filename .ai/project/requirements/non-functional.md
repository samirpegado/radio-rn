# Non-Functional Requirements

## Performance

- Abrir e paginar PDFs comuns sem travar a UI.
- Recentes e última página lida devem carregar rápido a partir do armazenamento local.

## Security

- Sem conta e sem envio de documentos a servidor.
- Pedir só as permissões necessárias para o arquivo escolhido, salvar, compartilhar e imprimir.
- Não incluir SDK de anúncios.

## Reliability

- App utilizável offline.
- Arquivo inválido mostra erro claro, sem crash.
- Progresso de leitura e preferências sobrevivem ao fechamento do app.

## Accessibility

- Alvos de toque confortáveis nas ações principais.
- Contraste adequado nos temas claro e escuro.
- Amarelo `#FFD44A` só para marcação, nunca como texto sobre fundo claro.

## Observability

- Sem tracking de anúncios.
- Falhas de abertura/salvamento devem ser visíveis para o usuário na própria UI.
