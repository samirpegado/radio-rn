import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../locale_controller.dart';
import '../theme/pdf_free_icons.dart';
import 'donation_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final current = Localizations.localeOf(context).languageCode;
    return Scaffold(
      appBar: AppBar(title: Text(t.settings)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(t.language, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'pt', label: Text('Português (BR)')),
              ButtonSegment(value: 'en', label: Text('English')),
            ],
            selected: {current},
            onSelectionChanged: (s) => LocaleController.instance.set(
                s.first == 'pt' ? const Locale('pt', 'BR') : const Locale('en')),
          ),
          const SizedBox(height: 24),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const PdfFreeIcon(PdfFreeIcons.heart),
            title: Text(t.donate),
            onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const DonationScreen())),
          ),
        ],
      ),
    );
  }
}
