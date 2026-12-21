import 'package:flutter/material.dart';
import '../models/transaction_model.dart';
import '../widgets/daily_limit_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final totalIncome = mockTransactions
        .where((t) => t.type == TransactionType.income)
        .fold(0.0, (sum, item) => sum + item.amount);

    final totalExpense = mockTransactions
        .where((t) => t.type == TransactionType.expense)
        .fold(0.0, (sum, item) => sum + item.amount);

    const monthlyBudget = 5000.0;
    final remainingDays = DateTime(DateTime.now().year, DateTime.now().month + 1, 0).day -
        DateTime.now().day;

    return Scaffold(
      appBar: AppBar(
        title: const Text('CepKontrol'),
        centerTitle: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DailyLimitCard(
            monthlyBudget: monthlyBudget,
            totalExpense: totalExpense,
            remainingDays: remainingDays == 0 ? 1 : remainingDays,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Toplam Gelir', style: TextStyle(color: Colors.grey)),
                        const SizedBox(height: 4),
                        Text(
                          '+${totalIncome.toStringAsFixed(0)} TL',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Toplam Gider', style: TextStyle(color: Colors.grey)),
                        const SizedBox(height: 4),
                        Text(
                          '-${totalExpense.toStringAsFixed(0)} TL',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.red,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            'Son Hareketler',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ...mockTransactions.map(
                (tx) => Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: tx.type == TransactionType.income
                      ? Colors.green.withValues(alpha: 0.15)
                      : Colors.red.withValues(alpha: 0.15),
                  child: Icon(
                    tx.type == TransactionType.income
                        ? Icons.arrow_downward
                        : Icons.arrow_upward,
                    color: tx.type == TransactionType.income ? Colors.green : Colors.red,
                  ),
                ),
                title: Text(tx.title),
                subtitle: Text('${tx.category} • ${tx.paymentMethod}'),
                trailing: Text(
                  '${tx.type == TransactionType.income ? '+' : '-'}${tx.amount.toStringAsFixed(0)} TL',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: tx.type == TransactionType.income ? Colors.green : Colors.red,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
