enum TransactionType { income, expense }

class TransactionModel {
  final String id;
  final String title;
  final double amount;
  final String category;
  final DateTime date;
  final TransactionType type;
  final String paymentMethod;
  final String? note;

  TransactionModel({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    required this.type,
    required this.paymentMethod,
    this.note,
  });
}

// Aşama 1 için geçici örnek veriler (Dummy Data)
final List<TransactionModel> mockTransactions = [
  TransactionModel(
    id: '1',
    title: 'KYK Bursu',
    amount: 3000,
    category: 'Burs/Gelir',
    date: DateTime.now().subtract(const Duration(days: 5)),
    type: TransactionType.income,
    paymentMethod: 'Banka Kartı',
    note: 'Aylık ödeme',
  ),
  TransactionModel(
    id: '2',
    title: 'Üniversite Yemekhane',
    amount: 45,
    category: 'Yemek',
    date: DateTime.now().subtract(const Duration(days: 1)),
    type: TransactionType.expense,
    paymentMethod: 'Nakit',
  ),
  TransactionModel(
    id: '3',
    title: 'Kafe - Kahve',
    amount: 120,
    category: 'Kafe',
    date: DateTime.now(),
    type: TransactionType.expense,
    paymentMethod: 'Kredi Kartı',
  ),
  TransactionModel(
    id: '4',
    title: 'Kırtasiye & Fotokopi',
    amount: 85,
    category: 'Eğitim',
    date: DateTime.now().subtract(const Duration(days: 2)),
    type: TransactionType.expense,
    paymentMethod: 'Nakit',
  ),
];
