import 'package:material_ui/material_ui.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Privacidade')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Política de privacidade', style: text.headlineSmall),
          const SizedBox(height: 8),
          Text(
            'Atualizada em 31 de dezembro de 2026.',
            style: text.bodySmall,
          ),
          const SizedBox(height: 20),
          const Text(
            'O Radio RN é um aplicativo gratuito, sem anúncios e sem conta. '
            'Esta política explica o que o app faz com os dados.',
          ),
          const SizedBox(height: 16),
          Text('O que fica só no aparelho', style: text.titleMedium),
          const SizedBox(height: 8),
          const Text(
            'Favoritos, volume, timer de sono e o cache do catálogo ficam '
            'no aparelho ou no navegador. Nada disso é enviado para um servidor nosso.',
          ),
          const SizedBox(height: 16),
          Text('O que o app consulta', style: text.titleMedium),
          const SizedBox(height: 8),
          const Text(
            'Ao abrir, o app lê o catálogo público de rádios no Supabase: '
            'nome, cidade, frequência, site e URL do stream. Essa leitura não '
            'pede login e não grava perfil de ouvinte.',
          ),
          const SizedBox(height: 16),
          Text('Streams das emissoras', style: text.titleMedium),
          const SizedBox(height: 8),
          const Text(
            'A reprodução conecta direto no stream público da rádio. '
            'O servidor da emissora pode registrar o acesso técnico, como '
            'qualquer site de rádio na internet. O Radio RN não retransmite '
            'nem grava o áudio.',
          ),
          const SizedBox(height: 16),
          Text('Doação e contato', style: text.titleMedium),
          const SizedBox(height: 8),
          const Text(
            'A doação via Pix é voluntária e acontece fora do app, no seu banco. '
            'Se você escrever para sgapps@gmail.com, usamos o e-mail só para responder.',
          ),
          const SizedBox(height: 16),
          Text('O que o app não faz', style: text.titleMedium),
          const SizedBox(height: 8),
          const Text(
            'Não há anúncios, analytics de propaganda, login, venda de dados '
            'nem sincronização de favoritos na nuvem.',
          ),
          const SizedBox(height: 16),
          Text('Contato', style: text.titleMedium),
          const SizedBox(height: 8),
          const SelectableText('SG APPS DESENVOLVIMENTO DE SOFTWARE\nsgapps@gmail.com'),
        ],
      ),
    );
  }
}
