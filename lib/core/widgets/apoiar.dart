import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Campanha de doação própria deste app (Império Digital).
const doarUrl = 'https://www.doativa.com/ajude-a-manter-o-caixa-e-fiado-gratis-para-mercadinhos';

/// Área fixa de apoio: nunca trava função, sem pop-up insistente.
class ApoiarCard extends StatelessWidget {
  const ApoiarCard({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Apoiar o app ❤️',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: scheme.onPrimaryContainer,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              'O Caixa e Fiado é grátis, sem propaganda e sem limite de '
              'clientes — feito pela Império Digital 👑 para o pequeno '
              'comércio do bairro. Se ele ajuda sua loja, uma doação de '
              'R\$ 5, R\$ 10 ou R\$ 15 mantém o projeto vivo. '
              'Compartilhar também ajuda muito!',
              style: TextStyle(color: scheme.onPrimaryContainer),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => launchUrl(
                Uri.parse(doarUrl),
                mode: LaunchMode.externalApplication,
              ),
              icon: const Icon(Icons.favorite, size: 18),
              label: const Text('Doar e apoiar'),
            ),
          ],
        ),
      ),
    );
  }
}
