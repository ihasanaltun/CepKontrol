import 'package:material_ui/material_ui.dart';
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
          'Aylık bütçe ${value.toStringAsFixed(0)} TL olarak güncellendi.',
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
            border: OutlineInputBorder(),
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

  @override
  Widget build(BuildContext context) {
    final totalExpense = _totalExpense;
    final totalIncome = _totalIncome;
    final remainingBudget =
        (_monthlyBudget - totalExpense).clamp(0.0, _monthlyBudget);
    final now = DateTime.now();
    final remainingDaysRaw =
        DateTime(now.year, now.month + 1, 0).day - now.day;
    final remainingDays = remainingDaysRaw <= 0 ? 1 : remainingDaysRaw;
    final dailyLimit = remainingBudget / remainingDays;
    final usageRatio =
        _monthlyBudget > 0 ? (totalExpense / _monthlyBudget).clamp(0.0, 1.0) : 0.0;
    final usagePercent = usageRatio * 100;
    final isOverWarning = usagePercent >= _alertThreshold;

    final expenseByCategory = _expenseByCategory;
    final allCategories = {
      ..._categoryLimits.keys,
      ...expenseByCategory.keys,
    }.toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bütçe ve Ayarlar'),
        actions: [
          IconButton(
            tooltip: 'Varsayılana Sıfırla',
            onPressed: _resetSettings,
            icon: const Icon(Icons.restart_alt),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            elevation: 2,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Aylık Bütçe Durumu',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Chip(
                        label: Text('%${usagePercent.toStringAsFixed(0)}'),
                        backgroundColor: isOverWarning
                            ? Colors.red.withValues(alpha: 0.15)
                            : Colors.teal.withValues(alpha: 0.15),
                        side: BorderSide.none,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${_monthlyBudget.toStringAsFixed(0)} TL',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: isOverWarning
                          ? Colors.red
                          : Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: usageRatio,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(8),
                    color: isOverWarning ? Colors.red : Colors.teal,
                    backgroundColor: Theme.of(context)
                        .colorScheme
                        .surfaceContainerHighest,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Harcanan: ${totalExpense.toStringAsFixed(0)} TL'),
                      Text('Kalan: ${remainingBudget.toStringAsFixed(0)} TL'),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Toplam Gelir: ${totalIncome.toStringAsFixed(0)} TL',
                        style: const TextStyle(color: Colors.green),
                      ),
                      Text(
                        'Günlük Limit: ${dailyLimit.toStringAsFixed(0)} TL',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Aylık Bütçe Hedefi',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _budgetController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Bütçe Tutarı',
                            suffixText: 'TL',
                            border: OutlineInputBorder(),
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
                      return ChoiceChip(
                        label: Text('${preset.toStringAsFixed(0)} TL'),
                        selected: _monthlyBudget == preset,
                        onSelected: (_) => _applyMonthlyBudget(preset),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Kategori Limitleri',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: allCategories.map((category) {
                final spent = expenseByCategory[category] ?? 0.0;
                final limit = _categoryLimits[category] ?? 1000.0;
                final ratio = limit > 0 ? (spent / limit).clamp(0.0, 1.0) : 0.0;
                final isExceeded = spent > limit;

                return ListTile(
                  onTap: () => _editCategoryLimit(category, limit),
                  title: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        category,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        '${spent.toStringAsFixed(0)} / ${limit.toStringAsFixed(0)} TL',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isExceeded ? Colors.red : null,
                        ),
                      ),
                    ],
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: LinearProgressIndicator(
                      value: ratio,
                      minHeight: 6,
                      borderRadius: BorderRadius.circular(6),
                      color: isExceeded ? Colors.red : Colors.teal,
                      backgroundColor: Theme.of(context)
                          .colorScheme
                          .surfaceContainerHighest,
                    ),
                  ),
                  trailing: const Icon(Icons.edit_outlined, size: 18),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Görünüm ve Bildirimler',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: Icon(
                    widget.isDarkMode ? Icons.dark_mode : Icons.light_mode,
                  ),
                  title: const Text('Karanlık Tema'),
                  subtitle: const Text('Uygulama görünümünü koyu moda geçir'),
                  value: widget.isDarkMode,
                  onChanged: widget.onThemeChanged,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.notifications_active_outlined),
                  title: const Text('Bütçe Aşım Uyarısı'),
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
                        const Text('Uyarı Eşiği'),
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
                        Text('%${_alertThreshold.toStringAsFixed(0)}'),
                      ],
                    ),
                  ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.alarm_outlined),
                  title: const Text('Günlük Harcama Hatırlatıcısı'),
                  subtitle:
                      const Text('Gün sonunda harcamalarını kaydetmeyi hatırlat'),
                  value: _dailyReminderEnabled,
                  onChanged: (value) {
                    setState(() => _dailyReminderEnabled = value);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('CepKontrol'),
              subtitle: Text(
                'Kayıtlı işlem sayısı: ${mockTransactions.length} • Sürüm 1.0.0',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
