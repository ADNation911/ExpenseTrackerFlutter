enum TransactionType { income, expense }

extension TransactionTypeX on TransactionType {
  String get label => this == TransactionType.income ? 'Income' : 'Expense';
}

class TransactionEntry {
  const TransactionEntry({
    required this.id,
    required this.amount,
    required this.type,
    required this.category,
    required this.date,
    required this.notes,
  });

  final String id;
  final double amount;
  final TransactionType type;
  final String category;
  final DateTime date;
  final String notes;

  bool get isIncome => type == TransactionType.income;

  TransactionEntry copyWith({
    String? id,
    double? amount,
    TransactionType? type,
    String? category,
    DateTime? date,
    String? notes,
  }) {
    return TransactionEntry(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      category: category ?? this.category,
      date: date ?? this.date,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'amount': amount,
      'type': type.name,
      'category': category,
      'date': date.toIso8601String(),
      'notes': notes,
    };
  }

  factory TransactionEntry.fromJson(Map<String, dynamic> json) {
    return TransactionEntry(
      id: json['id'] as String,
      amount: (json['amount'] as num).toDouble(),
      type: (json['type'] as String) == TransactionType.income.name
          ? TransactionType.income
          : TransactionType.expense,
      category: json['category'] as String,
      date: DateTime.parse(json['date'] as String),
      notes: json['notes'] as String? ?? '',
    );
  }
}

