import 'package:url_launcher/url_launcher.dart';

import '../models/company_profile.dart';
import '../models/invoice.dart';
import '../utils/format.dart';

String normalisePhone(String raw) {
  var digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.startsWith('00')) digits = digits.substring(2);
  if (digits.length <= 11) digits = '55$digits'; // Brasil: DDD + numero
  return digits;
}

Future<bool> openWhatsApp(String phone, String message) async {
  final number = normalisePhone(phone);
  if (number.length < 10) return false;
  final uri = Uri.parse(
    'https://wa.me/$number?text=${Uri.encodeComponent(message)}',
  );
  return launchUrl(uri, mode: LaunchMode.externalApplication);
}

String billMessage(CompanyProfile profile, Invoice invoice) {
  final b = StringBuffer()
    ..writeln('${profile.shopName} - Venda ${invoice.number}')
    ..writeln('Data: ${dateFmt(invoice.date)}')
    ..writeln('--------------------------------');
  for (final l in invoice.lines) {
    b.writeln('${l.productName} x${qty(l.qty)} = ${money(profile, l.amount)}');
  }
  b
    ..writeln('--------------------------------')
    ..writeln('Total: ${money(profile, invoice.total)}')
    ..writeln('Pago: ${money(profile, invoice.paidAmount)}');
  if (invoice.balanceDue > 0.009) {
    b.writeln('Saldo (fiado): ${money(profile, invoice.balanceDue)}');
  }
  b.writeln('Obrigado pela preferência!');
  return b.toString();
}

String reminderMessage(
  CompanyProfile profile,
  String partyName,
  double balance,
  DateTime? since,
) {
  final b = StringBuffer()
    ..writeln('Olá, $partyName! Tudo bem?')
    ..writeln(
      'Aqui é da ${profile.shopName}. Seu saldo no fiado está em ${money(profile, balance)}.',
    );
  if (since != null) {
    b.writeln('Esse saldo está aberto desde ${dateFmt(since)}.');
  }
  if (profile.strn.isNotEmpty) {
    b.writeln('Se preferir, pode pagar pelo Pix: ${profile.strn}');
  }
  b.writeln('Quando puder, passa aqui para acertar. Muito obrigado! 🙏');
  return b.toString();
}
