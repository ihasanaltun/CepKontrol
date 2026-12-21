import 'package:material_ui/material_ui.dart';
import '../models/transaction_model.dart';
import 'add_edit_transaction_screen.dart';

enum _TypeFilter { all, income, expense }

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  final TextEditingController _searchController = TextEditingController();
  _TypeFilter _selectedType = _TypeFilter.all;
  String _selectedCategory = 'Tümü';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<String> get _availableCategories {
    final categories = mockTransactions.map((t) => t.category).toSet().toList()
      ..sort();
    return ['Tümü', ...categories];
  }

  List<TransactionModel> get _filteredTransactions {
    final query = _searchController.text.trim().toLowerCase();

    final filtered = mockTransactions.where((tx) {
      if (_selectedType == _TypeFilter.income &&
          tx.type != TransactionType.income) {
        return false;
      }
      if (_selectedType == _TypeFilter.expense &&
          tx.type != TransactionType.expense) {
        return false;
      }
      if (_selectedCategory != 'Tümü' && tx.category != _selectedCategory) {
        return false;
      }
      if (query.isNotEmpty) {
        final inTitle = tx.title.toLowerCase().contains(query);
        final inCategory = tx.category.toLowerCase().contains(query);
        final inPayment = tx.paymentMethod.toLowerCase().contains(query);
        final inNote = tx.note?.toLowerCase().contains(query) ?? false;
        if (!inTitle && !inCategory && !inPayment && !inNote) {
          return false;
        }
      }
      return true;
    }).toList();

    filtered.sort((a, b) => b.date.compareTo(a.date));
    return filtered;
  }

  bool get _hasActiveFilters =>
      _searchController.text.trim().isNotEmpty ||
      _selectedType != _TypeFilter.all ||
      _selectedCategory != 'Tümü';

  void _resetFilters() {
    setState(() {
      _searchController.clear();
      _selectedType = _TypeFilter.all;
      _selectedCategory = 'Tümü';
    });
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day.$month.${date.year}';
  }

  IconData _categoryIcon(TransactionModel tx) {
    if (tx.type == TransactionType.income) {
      return Icons.arrow_downward;
    }
    switch (tx.category) {
      case 'Yemek':
        return Icons.restaurant;
      case 'Kafe':
        return Icons.local_cafe;
      case 'Eğitim':
        return Icons.school;
      case 'Ulaşım':
        return Icons.directions_bus;
      case 'Market':
        return Icons.shopping_cart;
      case 'Fatura':
        return Icons.receipt_long;
      case 'Eğlence':
        return Icons.movie;
      case 'Sağlık':
        return Icons.medical_services;
      default:
        return Icons.arrow_upward;
    }
  }

  Future<void> _openEditTransaction(TransactionModel tx) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddEditTransactionScreen(transaction: tx),
      ),
    );
    if (!mounted) return;
    setState(() {
      if (!_availableCategories.contains(_selectedCategory)) {
        _selectedCategory = 'Tümü';
      }
    });
  }

  void _deleteTransaction(TransactionModel tx) {
    final originalIndex = mockTransactions.indexOf(tx);
    if (originalIndex == -1) return;

    setState(() {
      mockTransactions.removeAt(originalIndex);
      if (!_availableCategories.contains(_selectedCategory)) {
        _selectedCategory = 'Tümü';
      }
    });

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('"${tx.title}" silindi.'),
        action: SnackBarAction(
          label: 'Geri Al',
          onPressed: () {
            if (!mounted) return;
            setState(() {
              final insertIndex =
                  originalIndex.clamp(0, mockTransactions.length);
              mockTransactions.insert(insertIndex, tx);
            });
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categories = _availableCategories;
    if (!categories.contains(_selectedCategory)) {
      _selectedCategory = 'Tümü';
    }

    final transactions = _filteredTransactions;
    final filteredIncome = transactions
        .where((t) => t.type == TransactionType.income)
        .fold(0.0, (sum, item) => sum + item.amount);
    final filteredExpense = transactions
        .where((t) => t.type == TransactionType.expense)
        .fold(0.0, (sum, item) => sum + item.amount);
    final netBalance = filteredIncome - filteredExpense;

    return Scaffold(
      appBar: AppBar(
        title: const Text('İşlemler'),
        actions: [
          if (_hasActiveFilters)
            IconButton(
              tooltip: 'Filtreleri Temizle',
              onPressed: _resetFilters,
              icon: const Icon(Icons.filter_alt_off),
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Başlık, kategori veya not ara...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<_TypeFilter>(
                    segments: const [
                      ButtonSegment<_TypeFilter>(
                        value: _TypeFilter.all,
                        label: Text('Tümü'),
                      ),
                      ButtonSegment<_TypeFilter>(
                        value: _TypeFilter.income,
                        label: Text('Gelir'),
                        icon: Icon(Icons.arrow_downward, size: 16),
                      ),
                      ButtonSegment<_TypeFilter>(
                        value: _TypeFilter.expense,
                        label: Text('Gider'),
                        icon: Icon(Icons.arrow_upward, size: 16),
                      ),
                    ],
                    selected: {_selectedType},
                    onSelectionChanged: (selection) {
                      setState(() => _selectedType = selection.first);
                    },
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = categories[index];
                final isSelected = category == _selectedCategory;
                return ChoiceChip(
                  label: Text(category),
                  selected: isSelected,
                  onSelected: (_) {
                    setState(() => _selectedCategory = category);
                  },
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Card(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _SummaryItem(
                      label: 'Gelir',
                      value: '+${filteredIncome.toStringAsFixed(0)} TL',
                      color: Colors.green,
                    ),
                    _SummaryItem(
                      label: 'Gider',
                      value: '-${filteredExpense.toStringAsFixed(0)} TL',
                      color: Colors.red,
                    ),
                    _SummaryItem(
                      label: 'Net (${transactions.length})',
                      value:
                          '${netBalance >= 0 ? '+' : ''}${netBalance.toStringAsFixed(0)} TL',
                      color: netBalance >= 0
                          ? Theme.of(context).colorScheme.primary
                          : Colors.red,
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: transactions.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.receipt_long_outlined,
                            size: 56,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant
                                .withValues(alpha: 0.6),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _hasActiveFilters
                                ? 'Seçili filtrelere uygun işlem bulunamadı.'
                                : 'Henüz kayıtlı işlem bulunmuyor.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          if (_hasActiveFilters) ...[
                            const SizedBox(height: 12),
                            OutlinedButton.icon(
                              onPressed: _resetFilters,
                              icon: const Icon(Icons.refresh),
                              label: const Text('Filtreleri Sıfırla'),
                            ),
                          ],
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                    itemCount: transactions.length,
                    itemBuilder: (context, index) {
                      final tx = transactions[index];
                      final isIncome = tx.type == TransactionType.income;
                      final accentColor = isIncome ? Colors.green : Colors.red;

                      return Dismissible(
                        key: ValueKey(tx.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          alignment: Alignment.centerRight,
                          decoration: BoxDecoration(
                            color: Colors.red.shade600,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Sil',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(width: 8),
                              Icon(Icons.delete_outline, color: Colors.white),
                            ],
                          ),
                        ),
                        onDismissed: (_) => _deleteTransaction(tx),
                        child: Card(
                          child: ListTile(
                            onTap: () => _openEditTransaction(tx),
                            leading: CircleAvatar(
                              backgroundColor:
                                  accentColor.withValues(alpha: 0.15),
                              child: Icon(
                                _categoryIcon(tx),
                                color: accentColor,
                              ),
                            ),
                            title: Text(
                              tx.title,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${tx.category} • ${tx.paymentMethod} • ${_formatDate(tx.date)}',
                                ),
                                if (tx.note != null &&
                                    tx.note!.trim().isNotEmpty)
                                  Text(
                                    tx.note!,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                                    ),
                                  ),
                              ],
                            ),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '${isIncome ? '+' : '-'}${tx.amount.toStringAsFixed(0)} TL',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                    color: accentColor,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Icon(
                                  Icons.edit_outlined,
                                  size: 14,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _SummaryItem({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: color,
          ),
        ),
      ],
    );
  }
}
