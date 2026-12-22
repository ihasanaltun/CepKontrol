import 'package:flutter/material.dart';
import '../models/transaction_model.dart';
import '../widgets/daily_limit_card.dart';

class DashboardScreen extends StatelessWidget {
  final int refreshToken;

  const DashboardScreen({super.key, this.refreshToken = 0});

  String _formatTL(double amount) {
    final fixed = amount.abs().toStringAsFixed(0);
    final intPart = fixed.replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    );
    return '$intPart TL';
  }

  IconData _categoryIcon(TransactionModel tx) {
    if (tx.type == TransactionType.income) {
      return Icons.account_balance_rounded;
    }
    switch (tx.category) {
      case 'Yemek':
        return Icons.restaurant_rounded;
      case 'Kafe':
        return Icons.local_cafe_rounded;
      case 'Eğitim':
        return Icons.school_rounded;
      case 'Ulaşım':
        return Icons.directions_bus_rounded;
      case 'Market':
        return Icons.shopping_cart_rounded;
      case 'Fatura':
        return Icons.receipt_long_rounded;
      case 'Eğlence':
        return Icons.movie_rounded;
      case 'Sağlık':
        return Icons.medical_services_rounded;
      default:
        return Icons.shopping_bag_rounded;
    }
  }

  Color _categoryColor(TransactionModel tx) {
    if (tx.type == TransactionType.income) {
      return const Color(0xFF10B981);
    }
    switch (tx.category) {
      case 'Yemek':
        return const Color(0xFFF26D5B);
      case 'Kafe':
        return const Color(0xFF0D9488);
      case 'Eğitim':
        return const Color(0xFFF59E0B);
      case 'Ulaşım':
        return const Color(0xFF3B82F6);
      case 'Market':
        return const Color(0xFF8B5CF6);
      case 'Fatura':
        return const Color(0xFF06B6D4);
      case 'Eğlence':
        return const Color(0xFFEC4899);
      case 'Sağlık':
        return const Color(0xFFEF4444);
      default:
        return const Color(0xFF14B8A6);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final totalIncome = mockTransactions
        .where((t) => t.type == TransactionType.income)
        .fold(0.0, (sum, item) => sum + item.amount);

    final totalExpense = mockTransactions
        .where((t) => t.type == TransactionType.expense)
        .fold(0.0, (sum, item) => sum + item.amount);

    const monthlyBudget = 5000.0;
    final now = DateTime.now();
    final remainingDays = DateTime(now.year, now.month + 1, 0).day - now.day;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'CepKontrol',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
        ),
        centerTitle: false,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: CircleAvatar(
              radius: 18,
              backgroundColor: colorScheme.primary.withValues(alpha: 0.14),
              child: Icon(
                Icons.person_outline_rounded,
                color: colorScheme.primary,
                size: 20,
              ),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
            children: [
              DailyLimitCard(
                monthlyBudget: monthlyBudget,
                totalExpense: totalExpense,
                remainingDays: remainingDays,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _SummaryMiniCard(
                      title: 'Toplam Gelir',
                      amount: '+${_formatTL(totalIncome)}',
                      trendIcon: Icons.trending_up_rounded,
                      badgeIcon: Icons.account_balance_wallet_rounded,
                      color: const Color(0xFF10B981),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _SummaryMiniCard(
                      title: 'Toplam Gider',
                      amount: '-${_formatTL(totalExpense)}',
                      trendIcon: Icons.trending_down_rounded,
                      badgeIcon: Icons.shopping_bag_rounded,
                      color: const Color(0xFFEF4444),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Son Hareketler',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${mockTransactions.length} işlem',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: colorScheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ...mockTransactions.map((tx) {
                final isIncome = tx.type == TransactionType.income;
                final amountColor = isIncome
                    ? const Color(0xFF10B981)
                    : const Color(0xFFEF4444);
                final badgeColor = _categoryColor(tx);

                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    leading: Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: badgeColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        _categoryIcon(tx),
                        color: badgeColor,
                        size: 22,
                      ),
                    ),
                    title: Text(
                      tx.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Text(
                        '${tx.category} • ${tx.paymentMethod}',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    trailing: Text(
                      '${isIncome ? '+' : '-'}${_formatTL(tx.amount)}',
                      style: TextStyle(
                        color: amountColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 15.5,
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryMiniCard extends StatelessWidget {
  final String title;
  final String amount;
  final IconData trendIcon;
  final IconData badgeIcon;
  final Color color;

  const _SummaryMiniCard({
    required this.title,
    required this.amount,
    required this.trendIcon,
    required this.badgeIcon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(trendIcon, color: color, size: 22),
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(badgeIcon, color: color, size: 19),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 12.5,
                color: colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                amount,
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}