import 'package:flutter/material.dart';

class DailyLimitCard extends StatelessWidget {
  final double monthlyBudget;
  final double totalExpense;
  final int remainingDays;

  const DailyLimitCard({
    super.key,
    required this.monthlyBudget,
    required this.totalExpense,
    required this.remainingDays,
  });

  @override
  Widget build(BuildContext context) {
    final remainingBudget = (monthlyBudget - totalExpense).clamp(0.0, monthlyBudget);
    final dailyLimit = remainingDays > 0 ? remainingBudget / remainingDays : 0.0;
    final progress = monthlyBudget > 0 ? (totalExpense / monthlyBudget).clamp(0.0, 1.0) : 0.0;

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Bugün Maksimum Harcayabileceğin',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            Text(
              '${dailyLimit.toStringAsFixed(2)} TL',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: progress >= 0.8 ? Colors.red : Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              borderRadius: BorderRadius.circular(8),
              color: progress >= 0.8 ? Colors.red : Colors.teal,
              backgroundColor: Colors.grey.shade300,
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Harcanan: ${totalExpense.toStringAsFixed(0)} TL'),
                Text('Kalan: ${remainingBudget.toStringAsFixed(0)} TL'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
