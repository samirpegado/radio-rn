import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/app_localizations.dart';

const pixKey = '64320778000160';
const pixKeyFormatted = '64.320.778/0001-60';
const pixName = 'SG APPS DESENVOLVIMENTO DE SOFTWARE';
const contactEmail = 'sgapps@gmail.com';

class DonationScreen extends StatelessWidget {
  const DonationScreen({super.key});

  // A App Store tende a recusar doacao fora da compra integrada (regra 3.1.1).
  bool get _showPix =>
      kIsWeb || defaultTargetPlatform != TargetPlatform.iOS;

  Future<void> _copy(BuildContext context, String text, String message) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _email(BuildContext context) async {
    final t = AppLocalizations.of(context)!;
    final uri = Uri.parse(
        'mailto:$contactEmail?subject=${Uri.encodeComponent(t.emailSubject)}');
    var opened = false;
    try {
      opened = await launchUrl(uri);
    } on PlatformException {
      opened = false;
    }
    // Sem app de e-mail: copia o endereco.
    if (!opened && context.mounted) {
      await _copy(context, contactEmail, t.emailCopied);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(t.donate)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (_showPix) ...[
            Text(t.donateTitle, style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(t.donateBody),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(t.pixKeyLabel, style: theme.textTheme.labelLarge),
                    const SizedBox(height: 4),
                    const SelectableText(pixKeyFormatted,
                        style: TextStyle(
                            fontSize: 22, fontWeight: FontWeight.w800)),
                    const Text(pixName),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => _copy(context, pixKey, t.pixCopied),
                      child: Text(t.copyPix),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(t.donateNote, style: theme.textTheme.bodySmall),
            const SizedBox(height: 32),
          ],
          Text(t.customTitle, style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          const SelectableText(contactEmail),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => _email(context),
            child: Text(t.contactUs),
          ),
        ],
      ),
    );
  }
}
