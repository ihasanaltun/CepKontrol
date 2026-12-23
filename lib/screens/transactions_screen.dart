import 'package:flutter/material.dart';
import '../models/transaction_model.dart';
import 'add_edit_transaction_screen.dart';

enum _TypeFilter { all, income, expense }

class TransactionsScreen extends StatefulWidget {
  final int refreshToken;

  const TransactionsScreen({super.key, this.refreshToken = 0});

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
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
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
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _SummaryItem(
                          label: 'Gelir',
                          value: '+${_formatTL(filteredIncome)}',
                          color: const Color(0xFF10B981),
                        ),
                        _SummaryItem(
                          label: 'Gider',
                          value: '-${_formatTL(filteredExpense)}',
                          color: const Color(0xFFEF4444),
                        ),
                        _SummaryItem(
                          label: 'Net (${transactions.length})',
                          value:
                              '${netBalance >= 0 ? '+' : '-'}${_formatTL(netBalance)}',
                          color: netBalance >= 0
                              ? Theme.of(context).colorScheme.primary
                              : const Color(0xFFEF4444),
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
                          final accentColor = isIncome
                              ? const Color(0xFF10B981)
                              : const Color(0xFFEF4444);
                          final badgeColor = _categoryColor(tx);

                          return Dismissible(
                            key: ValueKey(tx.id),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              margin: const EdgeInsets.symmetric(vertical: 4),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 20),
                              alignment: Alignment.centerRight,
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.error,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Sil',
                                    style: TextStyle(
                                      color:
                                          Theme.of(context).colorScheme.onError,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Icon(
                                    Icons.delete_outline,
                                    color:
                                        Theme.of(context).colorScheme.onError,
                                  ),
                                ],
                              ),
                            ),
                            onDismissed: (_) => _deleteTransaction(tx),
                            child: Card(
                              child: ListTile(
                                onTap: () => _openEditTransaction(tx),
                                leading: Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: badgeColor.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(13),
                                  ),
                                  child: Icon(
                                    _categoryIcon(tx),
                                    color: badgeColor,
                                    size: 21,
                                  ),
                                ),
                                title: Text(
                                  tx.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${tx.category} • ${tx.paymentMethod} • ${_formatDate(tx.date)}',
                                      style: TextStyle(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurfaceVariant,
                                      ),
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
                                      '${isIncome ? '+' : '-'}${_formatTL(tx.amount)}',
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
        ),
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
