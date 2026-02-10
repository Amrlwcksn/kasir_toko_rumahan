class TransactionItem {
  final int? id;
  final int? transactionId;
  final int? productId;
  final String productNameSnapshot;
  final int priceSnapshot;
  final int qty;
  final int subtotal;

  TransactionItem({
    this.id,
    this.transactionId,
    this.productId,
    required this.productNameSnapshot,
    required this.priceSnapshot,
    required this.qty,
    required this.subtotal,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'transaction_id': transactionId,
      'product_id': productId,
      'product_name_snapshot': productNameSnapshot,
      'price_snapshot': priceSnapshot,
      'qty': qty,
      'subtotal': subtotal,
    };
  }

  factory TransactionItem.fromMap(Map<String, dynamic> map) {
    return TransactionItem(
      id: map['id'],
      transactionId: map['transaction_id'],
      productId: map['product_id'],
      productNameSnapshot: map['product_name_snapshot'],
      priceSnapshot: map['price_snapshot'],
      qty: map['qty'],
      subtotal: map['subtotal'],
    );
  }
}

class TransactionModel {
  final int? id;
  final String invoiceNumber;
  final DateTime date;
  final int totalAmount;
  final int paymentAmount;
  final int changeAmount;
  final String paymentMethod;
  final List<TransactionItem> items;

  TransactionModel({
    this.id,
    required this.invoiceNumber,
    required this.date,
    required this.totalAmount,
    required this.paymentAmount,
    required this.changeAmount,
    required this.paymentMethod,
    this.items = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'invoice_number': invoiceNumber,
      'date': date.toIso8601String(),
      'total_amount': totalAmount,
      'payment_amount': paymentAmount,
      'change_amount': changeAmount,
      'payment_method': paymentMethod,
    };
  }

  factory TransactionModel.fromMap(
    Map<String, dynamic> map, {
    List<TransactionItem> items = const [],
  }) {
    return TransactionModel(
      id: map['id'],
      invoiceNumber: map['invoice_number'],
      date: DateTime.parse(map['date']),
      totalAmount: map['total_amount'],
      paymentAmount: map['payment_amount'],
      changeAmount: map['change_amount'],
      paymentMethod: map['payment_method'],
      items: items,
    );
  }
}
