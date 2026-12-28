import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/data/app_state.dart';
import '../../core/i18n/strings.dart';
import '../../core/models/expense.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/common.dart';

const expenseCategories = [
  'Geral',
  'Aluguel',
  'Luz/água/internet',
  'Salário',
  'Compra de estoque',
  'Transporte',
  'Alimentação',
  'Conserto',
];

class CashbookScreen extends ConsumerStatefulWidget {
  const CashbookScreen({super.key});

  @override
  ConsumerState<CashbookScreen> createState() => _CashbookScreenState();
}

class _CashbookScreenState extends ConsumerState<CashbookScreen> {
  DateTime _day = DateTime.now();

  Future<void> _addExpense() async {
    final title = TextEditingController();
    final amount = TextEditingController();
    var category = 'Geral';
    var method = 'Dinheiro';
    final form = GlobalKey<FormState>();
    final done = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nova despesa'),
        content: SizedBox(
          width: 400,
          child: Form(
            key: form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: title,
                  autofocus: true,
                  decoration: const InputDecoration(
                    labelText: 'Para que foi?',
                  ),
                  validator: requiredText,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: amount,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(labelText: 'Valor'),
                  validator: requiredText,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: category,
                        decoration: const InputDecoration(
                          labelText: 'Categoria',
                        ),
                        items: expenseCategories
                            .map(
                              (c) => DropdownMenuItem(value: c, child: Text(c)),
                            )
                            .toList(),
                        onChanged: (v) => category = v ?? 'Geral',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: method,
                        decoration: const InputDecoration(
                          labelText: 'Pago de',
                        ),
                        items: paymentMethods
                            .where((m) => m != 'Fiado')
                            .map(
                              (m) => DropdownMenuItem(value: m, child: Text(m)),
                            )
                            .toList(),
                        onChanged: (v) => method = v ?? 'Dinheiro',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              if (form.currentState!.validate()) Navigator.pop(ctx, true);
            },
            child: const Text('Salvar despesa'),
          ),
        ],
      ),
    );
    if (done == true) {
      ref
          .read(shopProvider.notifier)
          .addExpense(
            Expense(
              id: newId(),
              date: DateTime.now(),
              category: category,
              title: title.text.trim(),
              amount: parseAmount(amount.text),
              paymentMethod: method,
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(shopProvider);
    final p = state.profile;
    final s = Strings(p.isUrdu);

    final daySales = state.salesOn(_day);
    final dayReceived = state.receivedOn(_day);
    final dayExpenses = state.expenses
        .where((e) => isSameDay(e.date, _day))
        .fold(0.0, (sum, e) => sum + e.amount);
    final ledgerPaymentsIn = state.ledger
        .where((e) => isSameDay(e.date, _day) && e.kind == 'Pagamento recebido')
        .fold(0.0, (sum, e) => sum - e.delta);
    final cashNet = dayReceived + ledgerPaymentsIn - dayExpenses;

    final monthStart = DateTime(_day.year, _day.month, 1);
    final monthExpenses = state.expenses
        .where((e) => !e.date.isBefore(monthStart))
        .fold(0.0, (sum, e) => sum + e.amount);
    final byCategory = <String, double>{};
    for (final e in state.expenses) {
      byCategory[e.category] = (byCategory[e.category] ?? 0) + e.amount;
    }
    final categories = byCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left),
              onPressed: () =>
                  setState(() => _day = _day.subtract(const Duration(days: 1))),
            ),
            Text(dateFmt(_day), style: Theme.of(context).textTheme.titleMedium),
            IconButton(
              icon: const Icon(Icons.chevron_right),
              onPressed: () =>
                  setState(() => _day = _day.add(const Duration(days: 1))),
            ),
            if (!isSameDay(_day, DateTime.now()))
              TextButton(
                onPressed: () => setState(() => _day = DateTime.now()),
                child: const Text('Hoje'),
              ),
            const Spacer(),
            FilledButton.icon(
              onPressed: _addExpense,
              icon: const Icon(Icons.add, size: 18),
              label: Text(s.addExpense),
            ),
          ],
        ),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, c) {
            final cols = c.maxWidth > 900 ? 4 : 2;
            final cards = [
              KpiCard(
                label: 'Vendas em ${dateFmt(_day)}',
                value: money(p, daySales),
                icon: Icons.receipt_long_outlined,
              ),
              KpiCard(
                label: 'Dinheiro recebido',
                value: money(p, dayReceived + ledgerPaymentsIn),
                icon: Icons.payments_outlined,
                sub: ledgerPaymentsIn > 0
                    ? 'incl. pagamentos do fiado ${money(p, ledgerPaymentsIn)}'
                    : null,
              ),
              KpiCard(
                label: 'Despesas',
                value: money(p, dayExpenses),
                icon: Icons.outbox_outlined,
                accent: AppTheme.danger,
              ),
              KpiCard(
                label: 'Movimento líquido do caixa',
                value: money(p, cashNet),
                icon: Icons.account_balance_wallet_outlined,
                accent: cashNet >= 0 ? AppTheme.primary : AppTheme.danger,
              ),
            ];
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: cols,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: cols == 2 ? 1.55 : 1.45,
              ),
              itemCount: cards.length,
              itemBuilder: (_, i) => cards[i],
            );
          },
        ),
        SectionTitle(
          'Despesas',
          trailing: Text(
            'Este mês: ${money(p, monthExpenses)}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        Card(
          child: state.expenses.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'Nenhuma despesa ainda. Aluguel, luz, salário — anote aqui para fechar o dia certo.',
                  ),
                )
              : Column(
                  children: [
                    for (final e in state.expenses.take(30))
                      ListTile(
                        dense: true,
                        title: Text(e.title),
                        subtitle: Text(
                          '${e.category} - ${dateFmt(e.date)} - ${e.paymentMethod}',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '- ${money(p, e.amount)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: AppTheme.danger,
                              ),
                            ),
                            IconButton(
                              icon: Icon(
                                Icons.delete_outline,
                                size: 17,
                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                              ),
                              onPressed: () => ref
                                  .read(shopProvider.notifier)
                                  .deleteExpense(e.id),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
        ),
        if (categories.isNotEmpty) ...[
          const SectionTitle('Para onde vai o dinheiro (total)'),
          Card(
            child: Column(
              children: [
                for (final c in categories)
                  ListTile(
                    dense: true,
                    title: Text(c.key),
                    trailing: Text(
                      money(p, c.value),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 24),
      ],
    );
  }
}
