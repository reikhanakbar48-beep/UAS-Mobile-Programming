class Expense {
  final int? id;
  final String name;
  final int amount;
  final DateTime date;
  final String category;
  final int userId;

  const Expense({
    this.id,
    required this.name,
    required this.amount,
    required this.date,
    required this.category,
    required this.userId,
  });

  Expense copy({
    int? id,
    String? name,
    int? amount,
    DateTime? date,
    String? category,
    int? userId,
  }) =>
      Expense(
        id: id ?? this.id,
        name: name ?? this.name,
        amount: amount ?? this.amount,
        date: date ?? this.date,
        category: category ?? this.category,
        userId: userId ?? this.userId,
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'amount': amount,
        'date': date.toIso8601String(),
        'category': category,
        'userId': userId,
      };

  static Expense fromMap(Map<String, Object?> map) => Expense(
        id: map['id'] as int?,
        name: map['name'] as String,
        amount: map['amount'] as int,
        date: DateTime.parse(map['date'] as String),
        category: map['category'] as String,
        userId: map['userId'] as int,
      );
}
