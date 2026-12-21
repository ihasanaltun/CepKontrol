import 'package:flutter/material.dart';
import '../models/currency_model.dart';
import '../models/transaction_model.dart';
import '../widgets/summary_metric_card.dart';

class AnalyticsCurrencyScreen extends StatelessWidget {
  const AnalyticsCurrencyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final totalIncome = mockTransactions
        .where((t) => t.type == TransactionType.income)
        .fold(0.0, (sum, item) => sum + item.amount);

    final totalExpense = mockTransactions
        .where((t) => t.type == TransactionType.expense)
        .fold(0.0, (sum, item) => sum + item.amount);

    final netBalance = totalIncome - totalExpense;

    // Kategorilere göre harcama dağılımı
    final Map<String, double> expenseByCategory = {};
    for (final tx in mockTransactions) {
      if (tx.type == TransactionType.expense) {
        expenseByCategory[tx.category] =
            (expenseByCategory[tx.category] ?? 0.0) + tx.amount;
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Analiz & Döviz Kurları'),
        centerTitle: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Finansal Özet',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: SummaryMetricCard(
                  title: 'Toplam Gelir',
                  value: '₺${totalIncome.toStringAsFixed(0)}',
                  icon: Icons.trending_up,
                  color: Colors.green,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SummaryMetricCard(
                  title: 'Toplam Gider',
                  value: '₺${totalExpense.toStringAsFixed(0)}',
                  icon: Icons.trending_down,
                  color: Colors.red,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SummaryMetricCard(
            title: 'Net Durum',
            value: '₺${netBalance.toStringAsFixed(2)}',
            icon: Icons.account_balance_wallet,
            color: netBalance >= 0 ? Colors.blue : Colors.orange,
            subtitle: netBalance >= 0
                ? 'Bütçeniz pozitif durumda'
                : 'Giderleriniz gelirlerinizi aşıyor',
          ),
          const SizedBox(height: 24),
          const Text(
            'Kategoriye Göre Harcamalar',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          if (expenseByCategory.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('Henüz gider kaydı bulunmuyor.'),
              ),
            )
          else
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: expenseByCategory.entries.map((entry) {
                    final ratio = totalExpense > 0
                        ? (entry.value / totalExpense)
                        : 0.0;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                entry.key,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                '₺${entry.value.toStringAsFixed(2)} (%${(ratio * 100).toStringAsFixed(0)})',
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: ratio,
                              minHeight: 8,
                              backgroundColor: Colors.grey.shade200,
                              color: Colors.indigo,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          const SizedBox(height: 24),
          const Text(
            'Güncel Döviz Kurları',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          ...mockCurrencies.map((currency) {
            final isPositive = currency.changePercentage >= 0;
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.indigo.withOpacity(0.1),
                  child: Text(
                    currency.code.length > 3
                        ? currency.code.substring(0, 2)
                        : currency.code,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: Colors.indigo,
                    ),
                  ),
                ),
                title: Text(
                  '${currency.name} (${currency.code})',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  'Alış: ₺${currency.buyingRate.toStringAsFixed(2)}  |  Satış: ₺${currency.sellingRate.toStringAsFixed(2)}',
                ),
                trailing: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isPositive
                        ? Colors.green.withOpacity(0.15)
                        : Colors.red.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${isPositive ? '+' : ''}${currency.changePercentage.toStringAsFixed(2)}%',
                    style: TextStyle(
                      color: isPositive ? Colors.green : Colors.red,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}