# Radio RN: kit de identidade

1. Copie `assets/` e `lib/` para o projeto e junte `pubspec_trecho.yaml` ao `pubspec.yaml`.
2. Rode `flutter pub get`, `dart run flutter_launcher_icons` e `dart run flutter_native_splash:create`.
3. No main: `await FavoritesController.instance.load();` antes do `runApp`.
4. MaterialApp: `theme: radioRnTheme(radioRnLight), darkTheme: radioRnTheme(radioRnDark)`.
5. Android: para o e-mail de contato, declare no AndroidManifest.xml:
   <queries><intent><action android:name="android.intent.action.SENDTO"/><data android:scheme="mailto"/></intent></queries>

O kit nao inclui o player de audio nem a lista de radios.
Fonte Sora, licenca OFL.
