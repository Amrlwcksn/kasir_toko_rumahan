class CashMutation {
  final int? id;
  final int amount;
  final String type; // IN / OUT
  final String category; // MODAL, SALE, EXPENSE, MANUAL
  final String note;
  final DateTime date;

  CashMutation({
    this.id,
    required this.amount,
    required this.type,
    required this.category,
    required this.note,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'amount': amount,
      'type': type,
      'category': category,
      'note': note,
      'date': date.toIso8601String(),
    };
  }

  factory CashMutation.fromMap(Map<String, dynamic> map) {
    return CashMutation(
      id: map['id'],
      amount: map['amount'],
      type: map['type'],
      category: map['category'],
      note: map['note'],
      date: DateTime.parse(map['date']),
    );
  }
}
