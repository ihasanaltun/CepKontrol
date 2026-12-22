import 'package:flutter/material.dart';
import '../models/transaction_model.dart';

class AddEditTransactionScreen extends StatefulWidget {
  final TransactionModel? transaction;

  const AddEditTransactionScreen({super.key, this.transaction});

  @override
  State<AddEditTransactionScreen> createState() =>
      _AddEditTransactionScreenState();
}

class _AddEditTransactionScreenState extends State<AddEditTransactionScreen> {
  static const List<String> _expenseCategories = [
    'Yemek',
    'Kafe',
    'Eğitim',
    'Ulaşım',
    'Market',
    'Fatura',
    'Eğlence',
    'Sağlık',
    'Diğer',
  ];

  static const List<String> _incomeCategories = [
    'Burs/Gelir',
    'Maaş',
    'Harçlık',
    'Ek Gelir',
    'Diğer',
  ];

  static const List<String> _paymentMethods = [
    'Nakit',
    'Banka Kartı',
    'Kredi Kartı',
    'Havale / EFT',
  ];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;

  late TransactionType _type;
  late String _selectedCategory;
  late String _selectedPaymentMethod;
  late DateTime _selectedDate;

  bool get _isEditing => widget.transaction != null;

  @override
  void initState() {
    super.initState();
    final tx = widget.transaction;
    _type = tx?.type ?? TransactionType.expense;
    _titleController = TextEditingController(text: tx?.title ?? '');
    _amountController = TextEditingController(
      text: tx != null
          ? (tx.amount == tx.amount.truncateToDouble()
              ? tx.amount.toStringAsFixed(0)
              : tx.amount.toStringAsFixed(2))
          : '',
    );
    _noteController = TextEditingController(text: tx?.note ?? '');
    _selectedCategory = tx?.category ??
        (_type == TransactionType.income
            ? _incomeCategories.first
            : _expenseCategories.first);
    _selectedPaymentMethod = tx?.paymentMethod ?? _paymentMethods.first;
    _selectedDate = tx?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  List<String> get _currentCategories {
    final base = _type == TransactionType.income
        ? _incomeCategories
        : _expenseCategories;
    if (base.contains(_selectedCategory)) {
      return base;
    }
    return [_selectedCategory, ...base];
  }

  List<String> get _currentPaymentMethods {
    if (_paymentMethods.contains(_selectedPaymentMethod)) {
      return _paymentMethods;
    }
    return [_selectedPaymentMethod, ..._paymentMethods];
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day.$month.${date.year}';
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = picked);
    }
  }

  void _saveTransaction() {
    if (!_formKey.currentState!.validate()) return;

    final parsedAmount =
        double.parse(_amountController.text.trim().replaceAll(',', '.'));
    final trimmedNote = _noteController.text.trim();

    final savedTransaction = TransactionModel(
      id: widget.transaction?.id ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      amount: parsedAmount,
      category: _selectedCategory,
      date: _selectedDate,
      type: _type,
      paymentMethod: _selectedPaymentMethod,
      note: trimmedNote.isEmpty ? null : trimmedNote,
    );

    if (_isEditing) {
      final index = mockTransactions
          .indexWhere((item) => item.id == widget.transaction!.id);
      if (index != -1) {
        mockTransactions[index] = savedTransaction;
      } else {
        mockTransactions.insert(0, savedTransaction);
      }
    } else {
      mockTransactions.insert(0, savedTransaction);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isEditing ? 'İşlem güncellendi.' : 'Yeni işlem eklendi.',
        ),
      ),
    );
    Navigator.pop(context, savedTransaction);
  }

  Future<void> _confirmDelete() async {
    final tx = widget.transaction;
    if (tx == null) return;

    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('İşlemi Sil'),
        content: Text('"${tx.title}" işlemini silmek istediğinize emin misiniz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sil'),
          ),
        ],
      ),
    );

    if (shouldDelete == true && mounted) {
      mockTransactions.removeWhere((item) => item.id == tx.id);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('"${tx.title}" silindi.')),
      );
      Navigator.pop(context, true);
    }
  }

  IconData _paymentIcon(String method) {
    switch (method) {
      case 'Nakit':
        return Icons.payments_outlined;
      case 'Banka Kartı':
        return Icons.credit_card;
      case 'Kredi Kartı':
        return Icons.credit_score;
      case 'Havale / EFT':
        return Icons.account_balance_outlined;
      default:
        return Icons.wallet;
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = _currentCategories;
    final paymentMethods = _currentPaymentMethods;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'İşlemi Düzenle' : 'Yeni İşlem Ekle'),
        actions: [
          if (_isEditing)
            IconButton(
              tooltip: 'İşlemi Sil',
              onPressed: _confirmDelete,
              icon: Icon(
                Icons.delete_outline,
                color: Theme.of(context).colorScheme.error,
              ),
            ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SegmentedButton<TransactionType>(
                  segments: const [
                    ButtonSegment<TransactionType>(
                      value: TransactionType.expense,
                      label: Text('Gider'),
                      icon: Icon(Icons.arrow_upward),
                    ),
                    ButtonSegment<TransactionType>(
                      value: TransactionType.income,
                      label: Text('Gelir'),
                      icon: Icon(Icons.arrow_downward),
                    ),
                  ],
                  selected: {_type},
                  onSelectionChanged: (selection) {
                    final newType = selection.first;
                    setState(() {
                      _type = newType;
                      final targetList = newType == TransactionType.income
                          ? _incomeCategories
                          : _expenseCategories;
                      if (!targetList.contains(_selectedCategory)) {
                        _selectedCategory = targetList.first;
                      }
                    });
                  },
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _titleController,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'İşlem Başlığı',
                    hintText: 'Örn: Üniversite Yemekhane, KYK Bursu',
                    prefixIcon: Icon(Icons.title),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Lütfen bir başlık girin.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _amountController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Tutar',
                    hintText: '0.00',
                    prefixIcon: Icon(Icons.currency_lira),
                    suffixText: 'TL',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Lütfen tutar girin.';
                    }
                    final parsed =
                        double.tryParse(value.trim().replaceAll(',', '.'));
                    if (parsed == null || parsed <= 0) {
                      return 'Geçerli bir pozitif tutar girin.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                Text(
                  'Kategori',
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: categories.map((category) {
                    return ChoiceChip(
                      label: Text(category),
                      selected: _selectedCategory == category,
                      onSelected: (_) {
                        setState(() => _selectedCategory = category);
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
                Text(
                  'Ödeme Yöntemi',
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: paymentMethods.map((method) {
                    return ChoiceChip(
                      avatar: Icon(_paymentIcon(method), size: 18),
                      label: Text(method),
                      selected: _selectedPaymentMethod == method,
                      onSelected: (_) {
                        setState(() => _selectedPaymentMethod = method);
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
                Card(
                  margin: EdgeInsets.zero,
                  child: ListTile(
                    leading: const Icon(Icons.calendar_today_outlined),
                    title: const Text('İşlem Tarihi'),
                    subtitle: Text(_formatDate(_selectedDate)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: _pickDate,
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _noteController,
                  maxLines: 3,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Not (İsteğe Bağlı)',
                    hintText: 'İşlem hakkında ek bilgi...',
                    alignLabelWithHint: true,
                    prefixIcon: Icon(Icons.notes_outlined),
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _saveTransaction,
                  icon: Icon(_isEditing ? Icons.check : Icons.add),
                  label: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      _isEditing ? 'Değişiklikleri Kaydet' : 'İşlemi Kaydet',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
