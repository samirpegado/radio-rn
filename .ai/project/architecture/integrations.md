# Integrations

## External services

- Nenhum backend próprio.
- Renderização e edição local de PDF com `pdfrx` / PDFium.
- Anotações gravadas no PDF com `paperlet`.
- Seletor de arquivos com `file_picker`; compartilhamento com `share_plus`; impressão com `printing`.
- Cliente de e-mail do aparelho para contato (`sgapps@gmail.com`).
- Pix externo: o app só copia a chave CNPJ.

## Internal services

- Armazenamento local de idioma, recentes e progresso de leitura.
- Sistema de arquivos / Storage Access Framework do Android.

## Contracts and interfaces

- Intent Android `VIEW`/`SEND` com MIME `application/pdf`.
- Doação não altera capabilities do app.
