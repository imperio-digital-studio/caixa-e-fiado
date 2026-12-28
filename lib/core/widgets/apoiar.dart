import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

/// Campanha ÚNICA de doação da Império Digital (vale para todos os apps).
const doarUrl =
    'https://www.doativa.com/ajude-a-manter-o-orcamento-rapido-gratis-para-autonomos';

/// Área fixa de apoio: botão + QR Code da campanha única.
/// Nunca trava função, sem pop-up insistente.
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
            Row(
              children: [
                Image.asset(
                  'assets/branding/logo.png',
                  width: 40,
                  height: 40,
                  semanticLabel: 'Logo da Império Digital',
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Apoiar o app ❤️',
                    style:
                        Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: scheme.onPrimaryContainer,
                              fontWeight: FontWeight.bold,
                            ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    'O Controle de Fiado e Caixa é grátis, sem propaganda '
                    'e sem limite de clientes — feito pela Império '
                    'Digital 👑 para o pequeno comércio do bairro. '
                    'Se ele ajuda sua loja, doe R\$ 5, R\$ 10, R\$ 15 '
                    'ou outro valor na campanha única da Império '
                    'Digital e mantenha todos os apps grátis. '
                    'Toque no botão ou aponte a câmera de outro '
                    'celular para o QR Code. Compartilhar também '
                    'ajuda muito!',
                    style: TextStyle(color: scheme.onPrimaryContainer),
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  children: [
                    Semantics(
                      label: 'QR Code para doar na campanha única '
                          'da Império Digital',
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: QrImageView(
                          data: doarUrl,
                          size: 80,
                          backgroundColor: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'QR Code',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
              ],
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
