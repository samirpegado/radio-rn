import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import 'privacy_screen.dart';

const pixKey = '64320778000160';
const contactEmail = 'sgapps@gmail.com';

class DonationScreen extends StatelessWidget {
  const DonationScreen({super.key});

  Future<void> _copy(BuildContext context, String text, String message) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _email(BuildContext context) async {
    var opened = false;
    try {
      opened = await launchUrl(Uri.parse(
          'mailto:$contactEmail?subject=Software%20sob%20medida'));
    } on PlatformException {
      opened = false;
    }
    if (!opened && context.mounted) {
      await _copy(context, contactEmail, 'E-mail copiado');
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    // Oculto no iOS: risco de recusa pela regra 3.1.1 da App Store.
    final showPix = kIsWeb || defaultTargetPlatform != TargetPlatform.iOS;
    return Scaffold(
      appBar: AppBar(title: const Text('Doação')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (showPix) ...[
            Text('Apoie o Radio RN', style: text.headlineSmall),
            const SizedBox(height: 8),
            const Text('O Radio RN não tem anúncios. Se ele ajuda você, '
                'doe o valor que quiser por Pix.'),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Chave Pix (CNPJ)', style: text.labelLarge),
                    const SelectableText('64.320.778/0001-60',
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w800)),
                    const Text('SG APPS DESENVOLVIMENTO DE SOFTWARE'),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () =>
                          _copy(context, pixKey, 'Chave Pix copiada'),
                      child: const Text('Copiar chave Pix'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text('A doação é voluntária e não libera nenhum recurso.',
                style: text.bodySmall),
            const SizedBox(height: 32),
          ],
          Text('Precisa de um software sob medida?', style: text.titleLarge),
          const SizedBox(height: 8),
          const SelectableText(contactEmail),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => _email(context),
            child: const Text('Entre em contato'),
          ),
          const SizedBox(height: 24),
          TextButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const PrivacyScreen(),
                ),
              );
            },
            child: const Text('Política de privacidade'),
          ),
        ],
      ),
    );
  }
}
