# PDF Free: kit de identidade

1. Copie `assets/`, `lib/` e `l10n.yaml` para o projeto.
2. Junte o conteudo de `pubspec_trecho.yaml` ao `pubspec.yaml` (troque os `any` pelas versoes atuais com `flutter pub add`).
3. Rode:
   flutter pub get
   dart run flutter_launcher_icons
   dart run flutter_native_splash:create
4. No MaterialApp:
   theme: pdfFreeTheme(pdfFreeLight), darkTheme: pdfFreeTheme(pdfFreeDark)

Os logos em assets/brand ja estao com o texto em curvas. Ha versoes "PDF Free" e "PDF Livre".
## Idioma e doacao
- Abra `SettingsScreen` pelo icone de engrenagem e `DonationScreen` pelo coracao.
- O `lib/app.dart` substitui o MaterialApp do passo 4. O idioma escolhido fica salvo.
- Android, em AndroidManifest.xml dentro de <manifest>:
  <queries><intent><action android:name="android.intent.action.SENDTO"/><data android:scheme="mailto"/></intent></queries>
- iOS, em Info.plist: CFBundleLocalizations com `en` e `pt-BR`.
- No iOS a parte do Pix fica oculta (regra 3.1.1 da App Store). O contato continua.
- Na Play Store, a doacao nao pode liberar nada no app.

Amarelo: so para marcacao e destaque, nunca como texto sobre fundo claro.
Fonte Manrope, licenca OFL (assets/fonts/OFL.txt).
