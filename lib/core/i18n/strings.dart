/// Textos da interface em português do Brasil (Império Digital).
/// O parâmetro é mantido por compatibilidade com a base original.
class Strings {
  final bool urdu;
  const Strings(this.urdu);

  String get appName => 'Controle de Fiado e Caixa';
  String get dashboard => 'Início';
  String get pos => 'Caixa';
  String get inventory => 'Estoque';
  String get khata => 'Fiado';
  String get cashbook => 'Caixa do dia';
  String get reports => 'Relatórios';
  String get settings => 'Ajustes';

  String get todaySales => 'Vendas de hoje';
  String get monthSales => 'Vendas do mês';
  String get totalUdhaar => 'Fiado a receber';
  String get payables => 'A pagar a fornecedores';
  String get cashReceivedToday => 'Recebido hoje';
  String get stockValue => 'Valor do estoque (custo)';
  String get lowStock => 'Estoque baixo';
  String get recentInvoices => 'Vendas recentes';
  String get outstandingKhata => 'Fiado em aberto';

  String get newBill => 'Nova venda';
  String get searchProducts => 'Buscar produtos...';
  String get customer => 'Cliente';
  String get walkIn => 'Cliente do balcão';
  String get discount => 'Desconto';
  String get tax => 'Taxa/imposto (%)';
  String get total => 'Total';
  String get paid => 'Pago agora';
  String get balance => 'Saldo';
  String get saveBill => 'Salvar venda';
  String get cart => 'Venda atual';

  String get addProduct => 'Novo produto';
  String get addParty => 'Novo nome';
  String get recordPayment => 'Registrar pagamento';
  String get addExpense => 'Nova despesa';
  String get backup => 'Backup e restauração';
  String get loadSample => 'Carregar dados de exemplo';
}
