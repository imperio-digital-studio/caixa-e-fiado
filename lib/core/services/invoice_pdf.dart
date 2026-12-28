import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/company_profile.dart';
import '../models/invoice.dart';
import '../utils/format.dart';

Future<Uint8List> buildInvoicePdf(
  CompanyProfile profile,
  Invoice invoice,
) async {
  final doc = pw.Document();
  final light = PdfColors.grey200;
  final muted = PdfColors.grey700;

  pw.Widget cell(
    String text, {
    bool bold = false,
    pw.TextAlign align = pw.TextAlign.left,
    double size = 9.5,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4, horizontal: 5),
      child: pw.Text(
        text,
        textAlign: align,
        style: pw.TextStyle(
          fontSize: size,
          fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
    );
  }

  doc.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(36),
      build: (context) {
        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      profile.shopName,
                      style: pw.TextStyle(
                        fontSize: 19,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    if (profile.address.isNotEmpty)
                      pw.Text(
                        profile.address,
                        style: pw.TextStyle(fontSize: 9.5, color: muted),
                      ),
                    if (profile.phone.isNotEmpty)
                      pw.Text(
                        'Telefone: ${profile.phone}',
                        style: pw.TextStyle(fontSize: 9.5, color: muted),
                      ),
                    if (profile.ntn.isNotEmpty)
                      pw.Text(
                        'CPF/CNPJ: ${profile.ntn}',
                        style: pw.TextStyle(fontSize: 9.5, color: muted),
                      ),
                    if (profile.strn.isNotEmpty)
                      pw.Text(
                        'Pix: ${profile.strn}',
                        style: pw.TextStyle(fontSize: 9.5, color: muted),
                      ),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text(
                      'RECIBO DE VENDA',
                      style: pw.TextStyle(
                        fontSize: 14,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.Text(
                      'Nº: ${invoice.number}',
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                    pw.Text(
                      'Data: ${dateFmt(invoice.date)}',
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                  ],
                ),
              ],
            ),
            pw.SizedBox(height: 14),
            pw.Container(
              padding: const pw.EdgeInsets.all(8),
              decoration: pw.BoxDecoration(
                color: light,
                borderRadius: pw.BorderRadius.circular(4),
              ),
              child: pw.Row(
                children: [
                  pw.Text(
                    'Cliente: ',
                    style: pw.TextStyle(
                      fontSize: 10,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Text(
                    invoice.partyName,
                    style: const pw.TextStyle(fontSize: 10),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 12),
            pw.Table(
              border: pw.TableBorder.all(color: light, width: 0.7),
              columnWidths: {
                0: const pw.FlexColumnWidth(0.6),
                1: const pw.FlexColumnWidth(4.2),
                2: const pw.FlexColumnWidth(1),
                3: const pw.FlexColumnWidth(1.4),
                4: const pw.FlexColumnWidth(1.6),
              },
              children: [
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: PdfColors.grey100),
                  children: [
                    cell('#', bold: true),
                    cell('Item', bold: true),
                    cell('Qtd', bold: true, align: pw.TextAlign.right),
                    cell('Preço', bold: true, align: pw.TextAlign.right),
                    cell('Valor', bold: true, align: pw.TextAlign.right),
                  ],
                ),
                for (var i = 0; i < invoice.lines.length; i++)
                  pw.TableRow(
                    children: [
                      cell('${i + 1}'),
                      cell(invoice.lines[i].productName),
                      cell(
                        qty(invoice.lines[i].qty),
                        align: pw.TextAlign.right,
                      ),
                      cell(
                        money(profile, invoice.lines[i].unitPrice),
                        align: pw.TextAlign.right,
                      ),
                      cell(
                        money(profile, invoice.lines[i].amount),
                        align: pw.TextAlign.right,
                      ),
                    ],
                  ),
              ],
            ),
            pw.SizedBox(height: 12),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.end,
              children: [
                pw.SizedBox(
                  width: 220,
                  child: pw.Column(
                    children: [
                      _totalRow('Subtotal', money(profile, invoice.subtotal)),
                      if (invoice.discount > 0)
                        _totalRow(
                          'Desconto',
                          '- ${money(profile, invoice.discount)}',
                        ),
                      if (invoice.taxRate > 0)
                        _totalRow(
                          'Taxa/imposto (${qty(invoice.taxRate)}%)',
                          money(profile, invoice.taxAmount),
                        ),
                      _totalRow(
                        'Total',
                        money(profile, invoice.total),
                        bold: true,
                      ),
                      _totalRow(
                        'Pago (${invoice.paymentMethod})',
                        money(profile, invoice.paidAmount),
                      ),
                      if (invoice.balanceDue > 0.009)
                        _totalRow(
                          'Saldo (fiado)',
                          money(profile, invoice.balanceDue),
                          bold: true,
                        ),
                    ],
                  ),
                ),
              ],
            ),
            pw.Spacer(),
            if (invoice.note.isNotEmpty)
              pw.Text(
                'Obs.: ${invoice.note}',
                style: pw.TextStyle(fontSize: 9, color: muted),
              ),
            pw.SizedBox(height: 6),
            pw.Text(
              'Obrigado pela preferência!',
              style: const pw.TextStyle(fontSize: 9.5),
            ),
            pw.Text(
              'Gerado com o Controle de Fiado e Caixa, da Império Digital — seus dados ficam no seu aparelho.',
              style: pw.TextStyle(fontSize: 8, color: muted),
            ),
          ],
        );
      },
    ),
  );
  return doc.save();
}

pw.Widget _totalRow(String label, String value, {bool bold = false}) {
  final style = pw.TextStyle(
    fontSize: 10,
    fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
  );
  return pw.Padding(
    padding: const pw.EdgeInsets.symmetric(vertical: 2.5),
    child: pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(label, style: style),
        pw.Text(value, style: style),
      ],
    ),
  );
}
