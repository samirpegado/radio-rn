import 'package:material_ui/material_ui.dart';

import 'l10n/app_localizations.dart';
import 'locale_controller.dart';
import 'theme/pdf_free_theme.dart';

class PdfFreeApp extends StatelessWidget {
  const PdfFreeApp({super.key, required this.home});
  final Widget home;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale?>(
      valueListenable: LocaleController.instance,
      builder: (context, locale, _) => MaterialApp(
        onGenerateTitle: (context) => AppLocalizations.of(context)!.appName,
        theme: pdfFreeTheme(pdfFreeLight),
        darkTheme: pdfFreeTheme(pdfFreeDark),
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('pt', 'BR'), Locale('pt'), Locale('en')],
        localeResolutionCallback: (device, supported) =>
            device?.languageCode == 'pt'
                ? const Locale('pt', 'BR')
                : const Locale('en'),
        home: home,
      ),
    );
  }
}
