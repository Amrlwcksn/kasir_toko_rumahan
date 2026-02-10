class StockMovement {
  final int? id;
  final int productId;
  final String type; // 'IN' or 'OUT'
  final int qty;
  final String reference;
  final DateTime date;

  StockMovement({
    this.id,
    required this.productId,
    required this.type,
    required this.qty,
    required this.reference,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'product_id': productId,
      'type': type,
      'qty': qty,
      'reference': reference,
      'date': date.toIso8601String(),
    };
  }

  factory StockMovement.fromMap(Map<String, dynamic> map) {
    return StockMovement(
      id: map['id'],
      productId: map['product_id'],
      type: map['type'],
      qty: map['qty'],
      reference: map['reference'],
      date: DateTime.parse(map['date']),
    );
  }
}
