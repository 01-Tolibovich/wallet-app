class Transaction {
  final int? id;
  final String title;
  final double amount;
  final DateTime date;
  final bool isExpense; // true = расход, false = доход
  final String category;

  Transaction({
    this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.isExpense,
    required this.category,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'amount': amount,
    'date': date.toIso8601String(),
    'isExpense': isExpense ? 1 : 0,
    'category': category,
  };

  factory Transaction.fromMap(Map<String, dynamic> map) => Transaction(
    id: map['id'],
    title: map['title'],
    amount: map['amount'],
    date: DateTime.parse(map['date']),
    isExpense: map['isExpense'] == 1,
    category: map['category'],
  );
}