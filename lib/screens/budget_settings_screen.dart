import 'package:flutter/material.dart';
import '../models/transaction_model.dart';

class BudgetSettingsScreen extends StatefulWidget {
  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;

  const BudgetSettingsScreen({
    super.key,
    required this.isDarkMode,
    required this.onThemeChanged,
  });

  @override
  State<BudgetSettingsScreen> createState() => _BudgetSettingsScreenState();
}

class _BudgetSettingsScreenState extends State<BudgetSettingsScreen> {
  static const double _defaultMonthlyBudget = 5000.0;
  static const List<double> _budgetPresets = [3000, 5000, 7500, 10000];

  final TextEditingController _budgetController = TextEditingController();

  double _monthlyBudget = _defaultMonthlyBudget;
  double _alertThreshold = 80;
  bool _budgetAlertsEnabled = true;
  bool _dailyReminderEnabled = false;

  final Map<String, double> _categoryLimits = {
    'Yemek': 1500,
    'Kafe': 800,
    'Eğitim': 1000,
    'Ulaşım': 600,
    'Market': 1100,
  };

  @override
  void initState() {
    super.initState();
    _budgetController.text = _monthlyBudget.toStringAsFixed(0);
  }

  @override
  void dispose() {
    _budgetController.dispose();
    super.dispose();
  }

  String _formatNumber(double amount) {
    final fixed = amount.abs().toStringAsFixed(0);
    return fixed.replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    );
  }

  String _formatTL(double amount) => '${_formatNumber(amount)} TL';

  double get _totalExpense => mockTransactions
      .where((t) => t.type == TransactionType.expense)
      .fold(0.0, (sum, item) => sum + item.amount);

  double get _totalIncome => mockTransactions
      .where((t) => t.type == TransactionType.income)
      .fold(0.0, (sum, item) => sum + item.amount);

  Map<String, double> get _expenseByCategory {
    final map = <String, double>{};
    for (final tx in mockTransactions) {
      if (tx.type == TransactionType.expense) {
        map[tx.category] = (map[tx.category] ?? 0) + tx.amount;
      }
    }
    return map;
  }

  void _applyMonthlyBudget([double? preset]) {
    final value = preset ??
        double.tryParse(_budgetController.text.trim().replaceAll(',', '.'));
    if (value == null || value <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lütfen geçerli bir aylık bütçe tutarı girin.'),
        ),
      );
      return;
    }

    setState(() {
      _monthlyBudget = value;
      _budgetController.text = value.toStringAsFixed(0);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Aylık bütçe ${_formatTL(value)} olarak güncellendi.',
        ),
      ),
    );
  }

  Future<void> _editCategoryLimit(String category, double currentLimit) async {
    final controller =
        TextEditingController(text: currentLimit.toStringAsFixed(0));

    final updated = await showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('$category Bütçe Limiti'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'Aylık Limit',
            suffixText: 'TL',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal'),
          ),
          FilledButton(
            onPressed: () {
              final parsed = double.tryParse(
                controller.text.trim().replaceAll(',', '.'),
              );
              if (parsed != null && parsed > 0) {
                Navigator.pop(context, parsed);
              }
            },
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );

    controller.dispose();

    if (updated != null && mounted) {
      setState(() {
        _categoryLimits[category] = updated;
      });
    }
  }

  void _resetSettings() {
    setState(() {
      _monthlyBudget = _defaultMonthlyBudget;
      _budgetController.text = _defaultMonthlyBudget.toStringAsFixed(0);
      _alertThreshold = 80;
      _budgetAlertsEnabled = true;
      _dailyReminderEnabled = false;
      _categoryLimits
        ..clear()
        ..addAll({
          'Yemek': 1500,
          'Kafe': 800,
          'Eğitim': 1000,
          'Ulaşım': 600,
          'Market': 1100,
        });
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Bütçe ayarları varsayılana sıfırlandı.')),
    );
  }

  IconData _categoryIcon(String category) {
    switch (category) {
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
        return Icons.category_outlined;
    }
  }

  Color _categoryColor(String category) {
    switch (category) {
      case 'Yemek':
        return const Color(0xFFF26D5B);
      case 'Kafe':
        return const Color(0xFFF59E0B);
      case 'Eğitim':
        return const Color(0xFF8B5CF6);
      case 'Ulaşım':
        return const Color(0xFF3B82F6);
      case 'Market':
        return const Color(0xFF0D9488);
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
    final totalExpense = _totalExpense;
    final totalIncome = _totalIncome;
    final remainingBudget =
        (_monthlyBudget - totalExpense).clamp(0.0, _monthlyBudget);
    final now = DateTime.now();
    final remainingDaysRaw =
        DateTime(now.year, now.month + 1, 0).day - now.day;
    final remainingDays = remainingDaysRaw <= 0 ? 1 : remainingDaysRaw;
    final dailyLimit = remainingBudget / remainingDays;
    final usageRatio = _monthlyBudget > 0
        ? (totalExpense / _monthlyBudget).clamp(0.0, 1.0)
        : 0.0;
    final usagePercent = usageRatio * 100;
    final isOverWarning = usagePercent >= _alertThreshold;

    final expenseByCategory = _expenseByCategory;
    final allCategories = {
      ..._categoryLimits.keys,
      ...expenseByCategory.keys,
    }.toList();

    final heroGradientColors = isOverWarning
        ? const [Color(0xFFB91C1C), Color(0xFFDC2626), Color(0xFFEA580C)]
        : const [Color(0xFF0E746D), Color(0xFF0D9488), Color(0xFF1DB9A6)];

    final heroShadowColor = isOverWarning
        ? const Color(0xFFDC2626).withValues(alpha: 0.30)
        : const Color(0xFF0D9488).withValues(alpha: 0.30);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Bütçe ve Ayarlar',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 21),
        ),
        actions: [
          IconButton(
            tooltip: 'Varsayılana Sıfırla',
            onPressed: _resetSettings,
            icon: const Icon(Icons.restart_alt_rounded),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            children: [
              // 1. Gradient Hero Aylık Bütçe Durumu Kartı
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: heroGradientColors,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: heroShadowColor,
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _BudgetHeroDecorationPainter(),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(22),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Aylık Bütçe',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w500,
                                      color:
                                          Colors.white.withValues(alpha: 0.88),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      _formatTL(_monthlyBudget),
                                      style: const TextStyle(
                                        fontSize: 30,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                        letterSpacing: -0.5,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Kalan: ${_formatTL(remainingBudget)}',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w500,
                                      color:
                                          Colors.white.withValues(alpha: 0.92),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Toplam Gelir: ${_formatTL(totalIncome)}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color:
                                          Colors.white.withValues(alpha: 0.78),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                          Colors.white.withValues(alpha: 0.20),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      'Günlük Limit: ${_formatTL(dailyLimit)}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 16),
                            SizedBox(
                              width: 96,
                              height: 96,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  SizedBox(
                                    width: 96,
                                    height: 96,
                                    child: CircularProgressIndicator(
                                      value: usageRatio,
                                      strokeWidth: 9,
                                      strokeCap: StrokeCap.round,
                                      backgroundColor:
                                          Colors.white.withValues(alpha: 0.24),
                                      valueColor:
                                          const AlwaysStoppedAnimation<Color>(
                                        Colors.white,
                                      ),
                                    ),
                                  ),
                                  Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        '%${usagePercent.toStringAsFixed(0)}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        'Harcandı',
                                        style: TextStyle(
                                          color: Colors.white
                                              .withValues(alpha: 0.85),
                                          fontSize: 11,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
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
              ),
              const SizedBox(height: 18),

              // 2. Aylık Bütçe Hedefi & Hazır Preset Çipleri
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Aylık Bütçe Hedefi',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _budgetController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              decoration: const InputDecoration(
                                labelText: 'Bütçe Tutarı',
                                suffixText: 'TL',
                                isDense: true,
                              ),
                              onSubmitted: (_) => _applyMonthlyBudget(),
                            ),
                          ),
                          const SizedBox(width: 12),
                          FilledButton(
                            onPressed: () => _applyMonthlyBudget(),
                            child: const Text('Güncelle'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _budgetPresets.map((preset) {
                          final isSelected = _monthlyBudget == preset;
                          return ChoiceChip(
                            label: Text(_formatTL(preset)),
                            selected: isSelected,
                            showCheckmark: false,
                            shape: StadiumBorder(
                              side: BorderSide(
                                color: isSelected
                                    ? colorScheme.primary
                                    : colorScheme.outlineVariant,
                              ),
                            ),
                            onSelected: (_) => _applyMonthlyBudget(preset),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),

              // 3. Kategori Limitleri — 2 Sütunlu Grid Kartları
              const Text(
                'Kategori Limitleri',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              LayoutBuilder(
                builder: (context, constraints) {
                  final crossAxisCount = constraints.maxWidth < 320 ? 1 : 2;
                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: allCategories.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      mainAxisExtent: 120,
                    ),
                    itemBuilder: (context, index) {
                      final category = allCategories[index];
                      final spent = expenseByCategory[category] ?? 0.0;
                      final limit = _categoryLimits[category] ?? 1000.0;
                      final ratio =
                          limit > 0 ? (spent / limit).clamp(0.0, 1.0) : 0.0;
                      final percent = (ratio * 100).round();
                      final isExceeded = spent > limit;
                      final accentColor = isExceeded
                          ? const Color(0xFFEF4444)
                          : _categoryColor(category);

                      return Card(
                        margin: EdgeInsets.zero,
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => _editCategoryLimit(category, limit),
                          borderRadius: BorderRadius.circular(16),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 34,
                                      height: 34,
                                      decoration: BoxDecoration(
                                        color:
                                            accentColor.withValues(alpha: 0.14),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Icon(
                                        _categoryIcon(category),
                                        color: accentColor,
                                        size: 18,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        category,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14.5,
                                        ),
                                      ),
                                    ),
                                    Icon(
                                      Icons.edit_outlined,
                                      size: 16,
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ],
                                ),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text.rich(
                                    TextSpan(
                                      children: [
                                        TextSpan(
                                          text: _formatNumber(spent),
                                          style: TextStyle(
                                            fontSize: 14.5,
                                            fontWeight: FontWeight.bold,
                                            color: isExceeded
                                                ? const Color(0xFFEF4444)
                                                : colorScheme.onSurface,
                                          ),
                                        ),
                                        TextSpan(
                                          text: ' / ${_formatTL(limit)}',
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w500,
                                            color: colorScheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                Row(
                                  children: [
                                    Expanded(
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(6),
                                        child: LinearProgressIndicator(
                                          value: ratio,
                                          minHeight: 6,
                                          color: accentColor,
                                          backgroundColor: colorScheme
                                              .surfaceContainerHighest,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      '%$percent',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: isExceeded
                                            ? const Color(0xFFEF4444)
                                            : colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
              const SizedBox(height: 22),

              // 4. Görünüm ve Bildirimler
              const Text(
                'Görünüm ve Bildirimler',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Card(
                margin: EdgeInsets.zero,
                child: Column(
                  children: [
                    SwitchListTile(
                      secondary: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: colorScheme.primary.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Icon(
                          widget.isDarkMode
                              ? Icons.dark_mode_rounded
                              : Icons.light_mode_rounded,
                          color: colorScheme.primary,
                          size: 20,
                        ),
                      ),
                      title: const Text(
                        'Karanlık Tema',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: const Text(
                        'Uygulama görünümünü koyu moda geçir',
                      ),
                      value: widget.isDarkMode,
                      onChanged: widget.onThemeChanged,
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      secondary: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF59E0B)
                              .withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: const Icon(
                          Icons.notifications_active_outlined,
                          color: Color(0xFFF59E0B),
                          size: 20,
                        ),
                      ),
                      title: const Text(
                        'Bütçe Aşım Uyarısı',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        'Harcama %${_alertThreshold.toStringAsFixed(0)} seviyesine ulaşınca uyar',
                      ),
                      value: _budgetAlertsEnabled,
                      onChanged: (value) {
                        setState(() => _budgetAlertsEnabled = value);
                      },
                    ),
                    if (_budgetAlertsEnabled)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                        child: Row(
                          children: [
                            Text(
                              'Uyarı Eşiği',
                              style: TextStyle(
                                fontSize: 13,
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                            Expanded(
                              child: Slider(
                                value: _alertThreshold,
                                min: 50,
                                max: 100,
                                divisions: 10,
                                label: '%${_alertThreshold.toStringAsFixed(0)}',
                                onChanged: (value) {
                                  setState(() => _alertThreshold = value);
                                },
                              ),
                            ),
                            Text(
                              '%${_alertThreshold.toStringAsFixed(0)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    const Divider(height: 1),
                    SwitchListTile(
                      secondary: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: const Color(0xFF3B82F6)
                              .withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: const Icon(
                          Icons.alarm_rounded,
                          color: Color(0xFF3B82F6),
                          size: 20,
                        ),
                      ),
                      title: const Text(
                        'Günlük Harcama Hatırlatıcısı',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: const Text(
                        'Gün sonunda harcamalarını kaydetmeyi hatırlat',
                      ),
                      value: _dailyReminderEnabled,
                      onChanged: (value) {
                        setState(() => _dailyReminderEnabled = value);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Card(
                margin: EdgeInsets.zero,
                child: ListTile(
                  leading: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(
                      Icons.info_outline_rounded,
                      color: colorScheme.primary,
                      size: 20,
                    ),
                  ),
                  title: const Text(
                    'CepKontrol',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    'Kayıtlı işlem sayısı: ${mockTransactions.length} • Sürüm 1.0.0',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BudgetHeroDecorationPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final circlePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(
      Offset(size.width * 0.85, size.height * 0.22),
      64,
      circlePaint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.14, size.height * 0.96),
      52,
      circlePaint,
    );

    final wavePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final path = Path()
      ..moveTo(0, size.height * 0.65)
      ..quadraticBezierTo(
        size.width * 0.42,
        size.height * 0.30,
        size.width,
        size.height * 0.58,
      );
    canvas.drawPath(path, wavePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
