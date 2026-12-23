import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/currency_model.dart';
import '../models/transaction_model.dart';
import '../widgets/summary_metric_card.dart';

class AnalyticsCurrencyScreen extends StatelessWidget {
  const AnalyticsCurrencyScreen({super.key});

  static const List<Color> _fallbackPalette = [
    Color(0xFF0D9488),
    Color(0xFFF59E0B),
    Color(0xFFF26D5B),
    Color(0xFF3B82F6),
    Color(0xFF8B5CF6),
    Color(0xFF06B6D4),
    Color(0xFFEC4899),
  ];

  String _formatTL(double amount, {int decimals = 0}) {
    final fixed = amount.abs().toStringAsFixed(decimals);
    final parts = fixed.split('.');
    final intPart = parts[0].replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    );
    final sign = amount < 0 ? '-' : '';
    if (decimals > 0 && parts.length > 1) {
      return '$sign$intPart,${parts[1]} TL';
    }
    return '$sign$intPart TL';
  }

  Color _categoryColor(String category, int index) {
    switch (category) {
      case 'Kafe':
        return const Color(0xFF0D9488);
      case 'Eğitim':
        return const Color(0xFFF59E0B);
      case 'Yemek':
        return const Color(0xFFF26D5B);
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
        return _fallbackPalette[index % _fallbackPalette.length];
    }
  }

  String _currencyBadgeCode(String code) {
    if (code == 'ALTIN') return 'GAU';
    return code.length > 3 ? code.substring(0, 3) : code;
  }

  Color _currencyBadgeColor(String code, ColorScheme colorScheme) {
    switch (code) {
      case 'USD':
        return const Color(0xFF2563EB);
      case 'EUR':
        return const Color(0xFF4F46E5);
      case 'GBP':
        return const Color(0xFF7C3AED);
      case 'ALTIN':
        return const Color(0xFFD97706);
      default:
        return colorScheme.primary;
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

    final netBalance = totalIncome - totalExpense;
    final isNetPositive = netBalance >= 0;

    // Kategorilere göre harcama dağılımı (büyükten küçüğe sıralı)
    final Map<String, double> expenseByCategory = {};
    for (final tx in mockTransactions) {
      if (tx.type == TransactionType.expense) {
        expenseByCategory[tx.category] =
            (expenseByCategory[tx.category] ?? 0.0) + tx.amount;
      }
    }

    final sortedCategories = expenseByCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final donutSlices = [
      for (int i = 0; i < sortedCategories.length; i++)
        _DonutSlice(
          label: sortedCategories[i].key,
          value: sortedCategories[i].value,
          ratio:
              totalExpense > 0 ? sortedCategories[i].value / totalExpense : 0.0,
          color: _categoryColor(sortedCategories[i].key, i),
        ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Analiz & Döviz',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 21),
        ),
        centerTitle: false,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            children: [
              // 1. Kategoriye Göre Harcamalar — Donut Grafik Kartı
              if (donutSlices.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Text('Henüz gider kaydı bulunmuyor.'),
                  ),
                )
              else
                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final isCompact = constraints.maxWidth < 340;
                        final donutWidget = SizedBox(
                          width: 146,
                          height: 146,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              CustomPaint(
                                size: const Size(146, 146),
                                painter: _DonutChartPainter(
                                  slices: donutSlices,
                                  trackColor:
                                      colorScheme.surfaceContainerHighest,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        _formatTL(totalExpense),
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: colorScheme.onSurface,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Toplam Gider',
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );

                        final legendWidget = Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Kategoriye Göre Harcamalar',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: colorScheme.onSurface,
                              ),
                            ),
                            const SizedBox(height: 12),
                            ...donutSlices.map((slice) {
                              final percent = (slice.ratio * 100).round();
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 10,
                                      height: 10,
                                      decoration: BoxDecoration(
                                        color: slice.color,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        slice.label,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w500,
                                          color: colorScheme.onSurface,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      '%$percent',
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.bold,
                                        color: colorScheme.onSurface,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ],
                        );

                        if (isCompact) {
                          return Column(
                            children: [
                              donutWidget,
                              const SizedBox(height: 18),
                              legendWidget,
                            ],
                          );
                        }

                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            donutWidget,
                            const SizedBox(width: 20),
                            Expanded(child: legendWidget),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              const SizedBox(height: 14),

              // 2. Kompakt Net Durum Kartı
              _NetBalanceCard(
                netBalanceText:
                    '${isNetPositive ? '+' : ''}${_formatTL(netBalance)}',
                isPositive: isNetPositive,
                positiveColor: const Color(0xFF10B981),
                negativeColor: const Color(0xFFEF4444),
              ),
              const SizedBox(height: 12),

              // Gelir & Gider Özet Kartları
              Row(
                children: [
                  Expanded(
                    child: SummaryMetricCard(
                      title: 'Toplam Gelir',
                      value: '+${_formatTL(totalIncome)}',
                      icon: Icons.trending_up_rounded,
                      color: const Color(0xFF10B981),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SummaryMetricCard(
                      title: 'Toplam Gider',
                      value: '-${_formatTL(totalExpense)}',
                      icon: Icons.trending_down_rounded,
                      color: const Color(0xFFEF4444),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // 3. Güncel Döviz Kurları
              const Text(
                'Güncel Döviz Kurları',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              ...mockCurrencies.map((currency) {
                final isPositive = currency.changePercentage >= 0;
                final changeColor = isPositive
                    ? const Color(0xFF10B981)
                    : const Color(0xFFEF4444);
                final badgeColor =
                    _currencyBadgeColor(currency.code, colorScheme);
                final badgeText = _currencyBadgeCode(currency.code);

                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 46,
                              height: 36,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: badgeColor.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: badgeColor.withValues(alpha: 0.30),
                                ),
                              ),
                              child: Text(
                                badgeText,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                  color: badgeColor,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                '${currency.name} ($badgeText)',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: changeColor.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '${isPositive ? '+' : ''}${currency.changePercentage.toStringAsFixed(2)}%',
                                style: TextStyle(
                                  color: changeColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: colorScheme.surfaceContainerHighest
                                .withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Alış',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: colorScheme.onSurfaceVariant,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      _formatTL(
                                        currency.buyingRate,
                                        decimals: 2,
                                      ),
                                      style: TextStyle(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.bold,
                                        color: colorScheme.onSurface,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                width: 1,
                                height: 28,
                                color: colorScheme.outlineVariant
                                    .withValues(alpha: 0.6),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Satış',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: colorScheme.onSurfaceVariant,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      _formatTL(
                                        currency.sellingRate,
                                        decimals: 2,
                                      ),
                                      style: TextStyle(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.bold,
                                        color: colorScheme.onSurface,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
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

class _NetBalanceCard extends StatelessWidget {
  final String netBalanceText;
  final bool isPositive;
  final Color positiveColor;
  final Color negativeColor;

  const _NetBalanceCard({
    required this.netBalanceText,
    required this.isPositive,
    required this.positiveColor,
    required this.negativeColor,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final accent = isPositive ? positiveColor : negativeColor;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    accent.withValues(alpha: 0.20),
                    colorScheme.primary.withValues(alpha: 0.12),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                Icons.account_balance_wallet_rounded,
                color: accent,
                size: 28,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Net Durum',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    netBalanceText,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: accent,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.13),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isPositive
                              ? Icons.check_circle_rounded
                              : Icons.warning_amber_rounded,
                          size: 14,
                          color: accent,
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            isPositive
                                ? 'Bütçeniz pozitif durumda!'
                                : 'Giderleriniz gelirlerinizi aşıyor!',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: accent,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DonutSlice {
  final String label;
  final double value;
  final double ratio;
  final Color color;

  const _DonutSlice({
    required this.label,
    required this.value,
    required this.ratio,
    required this.color,
  });
}

class _DonutChartPainter extends CustomPainter {
  final List<_DonutSlice> slices;
  final Color trackColor;

  const _DonutChartPainter({
    required this.slices,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const strokeWidth = 22.0;
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, trackPaint);

    if (slices.isEmpty) return;

    final gapAngle = slices.length > 1 ? 0.04 : 0.0;
    var startAngle = -math.pi / 2;

    for (final slice in slices) {
      final rawSweep = slice.ratio * 2 * math.pi;
      if (rawSweep <= 0) continue;
      final sweepAngle = math.max(0.02, rawSweep - gapAngle);

      final paint = Paint()
        ..color = slice.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt;

      canvas.drawArc(
        rect,
        startAngle + gapAngle / 2,
        sweepAngle,
        false,
        paint,
      );

      startAngle += rawSweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutChartPainter oldDelegate) {
    return oldDelegate.slices != slices || oldDelegate.trackColor != trackColor;
  }
}