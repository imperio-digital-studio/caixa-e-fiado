import 'package:caixa_e_fiado/core/widgets/apoiar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_flutter/qr_flutter.dart';

void main() {
  test('doacao aponta para a campanha unica da Imperio Digital', () {
    expect(
      doarUrl,
      'https://www.doativa.com/'
      'ajude-a-manter-o-orcamento-rapido-gratis-para-autonomos',
    );
  });

  testWidgets('cartao de apoio mostra botao e QR Code', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: SingleChildScrollView(child: ApoiarCard())),
      ),
    );
    expect(find.text('Apoiar o app ❤️'), findsOneWidget);
    expect(find.text('Doar e apoiar'), findsOneWidget);
    expect(find.text('QR Code'), findsOneWidget);
    expect(find.byType(QrImageView), findsOneWidget);
    expect(find.byType(Image), findsOneWidget); // logo da Império Digital
    expect(find.textContaining('Controle de Fiado e Caixa'), findsOneWidget);
  });
}
