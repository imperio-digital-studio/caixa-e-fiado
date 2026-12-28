import '../models/company_profile.dart';
import '../models/expense.dart';
import '../models/invoice.dart';
import '../models/ledger_entry.dart';
import '../models/party.dart';
import '../models/product.dart';
import 'app_state.dart';

/// Mercadinho brasileiro de exemplo (dados fictícios, preços em reais).
/// O estoque já está depois das vendas, então as vendas de exemplo entram
/// como histórico, sem baixar o estoque de novo.
ShopState buildSampleData(CompanyProfile current) {
  final now = DateTime.now();
  DateTime daysAgo(int d, [int hour = 11]) =>
      DateTime(now.year, now.month, now.day, hour).subtract(Duration(days: d));

  final profile = current.copyWith(
    shopName: 'Mercadinho do Bairro (exemplo)',
    ownerName: '',
    phone: '',
    address: 'Rua das Flores, 123 — Centro',
    currencyCode: 'BRL',
    language: 'pt',
  );

  var n = 0;
  String pid() => 'exemplo-produto-${++n}';

  // nome, código, categoria, unidade, compra, venda, estoque, alerta
  final raw = <List<Object>>[
    ['Arroz branco 5kg', '7890000000017', 'Mercearia', 'un', 18.90, 24.90, 32.0, 8.0],
    ['Feijão carioca 1kg', '7890000000024', 'Mercearia', 'un', 5.40, 7.99, 48.0, 12.0],
    ['Açúcar cristal 1kg', '7890000000031', 'Mercearia', 'un', 3.10, 4.49, 60.0, 15.0],
    ['Café torrado 500g', '7890000000048', 'Mercearia', 'un', 14.50, 19.90, 22.0, 6.0],
    ['Óleo de soja 900ml', '7890000000055', 'Mercearia', 'un', 5.20, 7.49, 4.0, 10.0],
    ['Farinha de trigo 1kg', '7890000000062', 'Mercearia', 'un', 3.60, 5.29, 35.0, 10.0],
    ['Macarrão espaguete 500g', '7890000000079', 'Mercearia', 'un', 2.80, 4.19, 44.0, 12.0],
    ['Leite integral 1L', '7890000000086', 'Frios', 'un', 4.10, 5.99, 26.0, 12.0],
    ['Ovos brancos dúzia', '7890000000093', 'Frios', 'un', 8.90, 12.90, 18.0, 6.0],
    ['Pão francês', '7890000000109', 'Padaria', 'un', 0.60, 1.00, 80.0, 20.0],
    ['Refrigerante cola 2L', '7890000000116', 'Bebidas', 'un', 6.40, 9.49, 30.0, 10.0],
    ['Água mineral 500ml', '7890000000123', 'Bebidas', 'un', 0.90, 2.00, 72.0, 24.0],
    ['Sabão em pó 800g', '7890000000130', 'Limpeza', 'un', 9.80, 14.90, 14.0, 5.0],
    ['Detergente 500ml', '7890000000147', 'Limpeza', 'un', 1.70, 2.99, 3.0, 10.0],
    ['Papel higiênico 4 rolos', '7890000000154', 'Higiene', 'un', 5.60, 8.49, 25.0, 8.0],
    ['Sabonete 85g', '7890000000161', 'Higiene', 'un', 1.90, 3.49, 40.0, 12.0],
    ['Biscoito recheado 130g', '7890000000178', 'Doces', 'un', 2.10, 3.99, 55.0, 15.0],
    ['Chocolate ao leite 90g', '7890000000185', 'Doces', 'un', 4.30, 6.99, 28.0, 8.0],
    ['Banana prata', '7890000000192', 'Hortifruti', 'kg', 3.20, 5.99, 15.0, 5.0],
    ['Tomate', '7890000000208', 'Hortifruti', 'kg', 4.50, 8.99, 11.0, 4.0],
  ];

  final products = raw
      .map(
        (r) => Product(
          id: pid(),
          name: r[0] as String,
          sku: r[1] as String,
          category: r[2] as String,
          unit: r[3] as String,
          purchasePrice: r[4] as double,
          salePrice: r[5] as double,
          stock: r[6] as double,
          lowStockAt: r[7] as double,
          updatedAt: now,
        ),
      )
      .toList();

  Product byName(String part) =>
      products.firstWhere((p) => p.name.contains(part));

  final customers = <Party>[
    Party(id: 'exemplo-cliente-1', name: 'Maria das Graças', phone: '15999990001', address: 'Rua A, 10', type: PartyType.customer, creditLimit: 300, createdAt: daysAgo(40)),
    Party(id: 'exemplo-cliente-2', name: 'José Carlos', phone: '15999990002', address: 'Rua B, 25', type: PartyType.customer, creditLimit: 200, createdAt: daysAgo(35)),
    Party(id: 'exemplo-cliente-3', name: 'Ana Paula', phone: '15999990003', address: 'Rua C, 7', type: PartyType.customer, creditLimit: 250, createdAt: daysAgo(28)),
    Party(id: 'exemplo-cliente-4', name: 'Seu Antônio', phone: '15999990004', address: 'Rua D, 100', type: PartyType.customer, createdAt: daysAgo(18)),
    Party(id: 'exemplo-cliente-5', name: 'Fernanda Lima', phone: '15999990005', address: 'Rua E, 3', type: PartyType.customer, createdAt: daysAgo(9)),
  ];
  final suppliers = <Party>[
    Party(id: 'exemplo-fornecedor-1', name: 'Atacadão Distribuidora (exemplo)', phone: '1533330001', address: 'Distrito Industrial', type: PartyType.supplier, createdAt: daysAgo(45)),
    Party(id: 'exemplo-fornecedor-2', name: 'Laticínios Vale Verde (exemplo)', phone: '1533330002', address: 'Estrada Velha, km 2', type: PartyType.supplier, createdAt: daysAgo(30)),
  ];

  Invoice inv(String id, String number, DateTime date, Party? party,
      List<InvoiceLine> lines,
      {double paid = 0, String method = 'Dinheiro', double discount = 0}) {
    return Invoice(
      id: id,
      number: number,
      date: date,
      partyId: party?.id,
      partyName: party?.name ?? 'Cliente do balcão',
      lines: lines,
      discount: discount,
      paidAmount: paid,
      paymentMethod: method,
    );
  }

  InvoiceLine line(Product p, double q) => InvoiceLine(
        productId: p.id,
        productName: p.name,
        unit: p.unit,
        qty: q,
        unitPrice: p.salePrice,
        costPrice: p.purchasePrice,
      );

  final arroz = byName('Arroz');
  final feijao = byName('Feijão');
  final oleo = byName('Óleo');
  final leite = byName('Leite');
  final cafe = byName('Café');
  final refri = byName('Refrigerante');
  final sabao = byName('Sabão');

  final invoices = <Invoice>[
    inv('exemplo-venda-1', 'VENDA-0001', daysAgo(6), customers[0],
        [line(arroz, 1), line(feijao, 2), line(oleo, 1)], paid: 20, method: 'Dinheiro'),
    inv('exemplo-venda-2', 'VENDA-0002', daysAgo(5), customers[1],
        [line(leite, 4), line(cafe, 1)], paid: 0, method: 'Fiado'),
    inv('exemplo-venda-3', 'VENDA-0003', daysAgo(3), null,
        [line(refri, 2), line(sabao, 1)], paid: 2 * 9.49 + 14.90, method: 'Pix'),
    inv('exemplo-venda-4', 'VENDA-0004', daysAgo(1), customers[2],
        [line(cafe, 1), line(feijao, 3)], paid: 15, method: 'Dinheiro'),
    inv('exemplo-venda-5', 'VENDA-0005', daysAgo(0, 10), customers[3],
        [line(arroz, 1), line(oleo, 2)], paid: 39.88, method: 'Pix'),
    inv('exemplo-venda-6', 'VENDA-0006', daysAgo(0, 12), null,
        [line(leite, 2)], paid: 11.98, method: 'Dinheiro'),
  ];

  final ledger = <LedgerEntry>[];
  for (final i in invoices) {
    if (i.balanceDue > 0 && i.partyId != null) {
      ledger.add(LedgerEntry(
        id: 'exemplo-fiado-${i.id}',
        partyId: i.partyId!,
        date: i.date,
        kind: 'Venda fiada ${i.number}',
        delta: i.balanceDue,
        paymentMethod: 'Fiado',
        invoiceId: i.id,
      ));
    }
  }
  ledger.addAll([
    LedgerEntry(id: 'exemplo-p1', partyId: customers[0].id, date: daysAgo(2),
        kind: 'Pagamento recebido', delta: -15, paymentMethod: 'Pix', note: 'Pagamento parcial'),
    LedgerEntry(id: 'exemplo-p2', partyId: customers[3].id, date: daysAgo(12),
        kind: 'Fiado antigo', delta: 87.50, paymentMethod: 'Fiado', note: 'Saldo da caderneta de papel'),
    LedgerEntry(id: 'exemplo-p3', partyId: customers[4].id, date: daysAgo(4),
        kind: 'Fiado antigo', delta: 42.00, paymentMethod: 'Fiado', note: 'Saldo da caderneta de papel'),
    LedgerEntry(id: 'exemplo-s1', partyId: suppliers[0].id, date: daysAgo(7),
        kind: 'Compra de estoque a prazo', delta: 1850, paymentMethod: 'Fiado', note: 'Compra da semana'),
    LedgerEntry(id: 'exemplo-s2', partyId: suppliers[0].id, date: daysAgo(3),
        kind: 'Pagamento feito', delta: -1000, paymentMethod: 'Transferência'),
    LedgerEntry(id: 'exemplo-s3', partyId: suppliers[1].id, date: daysAgo(2),
        kind: 'Compra de estoque a prazo', delta: 420, paymentMethod: 'Fiado', note: 'Leite e derivados'),
  ]);

  final expenses = <Expense>[
    Expense(id: 'exemplo-d1', date: daysAgo(1), category: 'Luz/água/internet',
        title: 'Conta de luz', amount: 386.40, paymentMethod: 'Pix'),
    Expense(id: 'exemplo-d2', date: daysAgo(2), category: 'Aluguel',
        title: 'Aluguel da loja', amount: 1500, paymentMethod: 'Transferência'),
    Expense(id: 'exemplo-d3', date: daysAgo(0, 9), category: 'Transporte',
        title: 'Combustível para buscar mercadoria', amount: 80, paymentMethod: 'Dinheiro'),
    Expense(id: 'exemplo-d4', date: daysAgo(4), category: 'Salário',
        title: 'Adiantamento da ajudante', amount: 600, paymentMethod: 'Pix'),
  ];

  return ShopState(
    products: products,
    parties: [...customers, ...suppliers],
    invoices: invoices.reversed.toList(),
    ledger: ledger,
    expenses: expenses,
    profile: profile,
    invoiceSeq: 6,
  );
}
