import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../models/transaction.dart';
import '../repositories/kasir_repository.dart';

class CashierCartItem {
  final Product product;
  int quantity;

  CashierCartItem({required this.product, this.quantity = 1});

  int get subtotal => product.price * quantity;
}

class CashierProvider with ChangeNotifier {
  final ProductRepository _productRepo = ProductRepository();
  final TransactionRepository _transactionRepo = TransactionRepository();

  List<CashierCartItem> _cart = [];
  List<CashierCartItem> get cart => _cart;

  int _todayRevenue = 0;
  int get todayRevenue => _todayRevenue;

  CashierProvider() {
    fetchTodayRevenue();
  }

  int get totalAmount => _cart.fold(0, (sum, item) => sum + item.subtotal);

  Future<void> fetchTodayRevenue() async {
    _todayRevenue = await _transactionRepo.getTodayRevenue();
    notifyListeners();
  }

  void addToCart(Product product) {
    final index = _cart.indexWhere((item) {
      if (product.id != null) {
        return item.product.id == product.id;
      } else {
        return item.product.code == product.code && item.product.id == null;
      }
    });
    if (index >= 0) {
      _cart[index].quantity++;
    } else {
      _cart.add(CashierCartItem(product: product));
    }
    notifyListeners();
  }

  void removeFromCart(int? productId, {String? manualCode}) {
    _cart.removeWhere((item) {
      if (manualCode != null) {
        return item.product.code == manualCode && item.product.id == null;
      }
      return item.product.id == productId;
    });
    notifyListeners();
  }

  void updateQuantity(int? productId, int delta, {String? manualCode}) {
    final index = _cart.indexWhere((item) {
      if (manualCode != null) {
        return item.product.code == manualCode && item.product.id == null;
      }
      return item.product.id == productId;
    });
    if (index >= 0) {
      _cart[index].quantity += delta;
      if (_cart[index].quantity <= 0) {
        _cart.removeAt(index);
      }
      notifyListeners();
    }
  }

  void clearCart() {
    _cart.clear();
    notifyListeners();
  }

  Future<String?> checkout(int paymentAmount, String paymentMethod) async {
    if (_cart.isEmpty) return null;

    final invoiceNumber = 'INV-${DateTime.now().millisecondsSinceEpoch}';
    final transaction = TransactionModel(
      invoiceNumber: invoiceNumber,
      date: DateTime.now(),
      totalAmount: totalAmount,
      paymentAmount: paymentAmount,
      changeAmount: paymentAmount - totalAmount,
      paymentMethod: paymentMethod,
      items: _cart
          .map(
            (item) => TransactionItem(
              productId: item.product.id,
              productNameSnapshot: item.product.name,
              priceSnapshot: item.product.price,
              qty: item.quantity,
              subtotal: item.subtotal,
            ),
          )
          .toList(),
    );

    try {
      await _transactionRepo.createTransaction(transaction);
      clearCart();
      await fetchTodayRevenue();
      return invoiceNumber;
    } catch (e) {
      print('Checkout error: $e');
      return null;
    }
  }

  Future<void> resetHistory() async {
    await _transactionRepo.deleteAllTransactions();
    clearCart(); // Added: Clear active cart on reset
    await fetchTodayRevenue();
    notifyListeners();
  }
}
