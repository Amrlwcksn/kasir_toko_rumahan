import 'package:flutter/foundation.dart';
import '../models/cash_mutation.dart';
import '../repositories/cash_repository.dart';

class CashProvider with ChangeNotifier {
  final CashRepository _cashRepo = CashRepository();
  int _balance = 0;
  List<CashMutation> _mutations = [];

  int get balance => _balance;
  List<CashMutation> get mutations => _mutations;

  CashProvider() {
    fetchBalance();
  }

  Future<void> fetchBalance() async {
    _balance = await _cashRepo.getTotalCashBalance();
    _mutations = await _cashRepo.getAllMutations();
    notifyListeners();
  }

  Future<void> addMutation({
    required int amount,
    required String type,
    required String category,
    required String note,
  }) async {
    final mutation = CashMutation(
      amount: amount,
      type: type,
      category: category,
      note: note,
      date: DateTime.now(),
    );
    await _cashRepo.insertMutation(mutation);
    await fetchBalance();
  }

  // Helper for adding starting capital
  Future<void> addModal(int amount) async {
    await addMutation(
      amount: amount,
      type: 'IN',
      category: 'MODAL',
      note: 'Modal Awal Hari Ini',
    );
  }

  // Helper for adding sale revenue
  Future<void> addSale(int amount, String invoice) async {
    await addMutation(
      amount: amount,
      type: 'IN',
      category: 'SALE',
      note: 'Penjualan: $invoice',
    );
  }

  // Helper for adding expense
  Future<void> addExpense(int amount, String note) async {
    await addMutation(
      amount: amount,
      type: 'OUT',
      category: 'EXPENSE',
      note: note,
    );
  }

  Future<void> resetBalance() async {
    await _cashRepo.deleteAllMutations();
    await fetchBalance();
    notifyListeners();
  }
}
