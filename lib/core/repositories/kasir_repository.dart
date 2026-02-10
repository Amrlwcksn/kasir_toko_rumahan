import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '../models/product.dart';
import '../models/stock_movement.dart';
import '../models/transaction.dart';
import '../../database/database_helper.dart';

class ProductRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<int> insertProduct(Product product) async {
    final db = await _dbHelper.database;
    return await db.insert('products', product.toMap());
  }

  Future<List<Product>> getAllProducts() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'products',
      orderBy: 'name ASC',
    );
    return List.generate(maps.length, (i) => Product.fromMap(maps[i]));
  }

  Future<Product?> getProductByCode(String code) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'products',
      where: 'code = ?',
      whereArgs: [code],
    );
    if (maps.isEmpty) return null;
    return Product.fromMap(maps.first);
  }

  Future<int> updateProduct(Product product) async {
    final db = await _dbHelper.database;
    return await db.update(
      'products',
      product.toMap(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  Future<int> deleteProduct(int id) async {
    final db = await _dbHelper.database;
    return await db.delete('products', where: 'id = ?', whereArgs: [id]);
  }

  // Stock operations
  Future<void> adjustStock(
    int productId,
    int qty,
    String type,
    String reference,
  ) async {
    final db = await _dbHelper.database;
    await db.transaction((txn) async {
      // 1. Get current stock
      final List<Map<String, dynamic>> products = await txn.query(
        'products',
        columns: ['stock'],
        where: 'id = ?',
        whereArgs: [productId],
      );

      if (products.isEmpty) return;

      int currentStock = products.first['stock'];
      int newStock = type == 'IN' ? currentStock + qty : currentStock - qty;

      // 2. Update product stock
      await txn.update(
        'products',
        {'stock': newStock, 'updated_at': DateTime.now().toIso8601String()},
        where: 'id = ?',
        whereArgs: [productId],
      );

      // 3. Log stock movement
      await txn.insert('stock_movements', {
        'product_id': productId,
        'type': type,
        'qty': qty,
        'reference': reference,
        'date': DateTime.now().toIso8601String(),
      });
    });
  }
}

class TransactionRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<int> createTransaction(TransactionModel transaction) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      // 1. Insert transaction header
      final id = await txn.insert('transactions', transaction.toMap());

      // 2. Insert transaction items and update stock
      for (var item in transaction.items) {
        await txn.insert('transaction_items', {
          'transaction_id': id,
          'product_id': item.productId,
          'product_name_snapshot': item.productNameSnapshot,
          'price_snapshot': item.priceSnapshot,
          'qty': item.qty,
          'subtotal': item.subtotal,
        });

        // 3. Decrease stock
        if (item.productId != null) {
          final List<Map<String, dynamic>> products = await txn.query(
            'products',
            columns: ['stock'],
            where: 'id = ?',
            whereArgs: [item.productId],
          );

          if (products.isNotEmpty) {
            int currentStock = products.first['stock'];
            await txn.update(
              'products',
              {
                'stock': currentStock - item.qty,
                'updated_at': DateTime.now().toIso8601String(),
              },
              where: 'id = ?',
              whereArgs: [item.productId],
            );

            // Log stock movement
            await txn.insert('stock_movements', {
              'product_id': item.productId,
              'type': 'OUT',
              'qty': item.qty,
              'reference': 'Sale: ${transaction.invoiceNumber}',
              'date': DateTime.now().toIso8601String(),
            });
          }
        }
      }
      return id;
    });
  }

  Future<List<TransactionModel>> getAllTransactions() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'transactions',
      orderBy: 'date DESC',
    );

    List<TransactionModel> transactions = [];
    for (var map in maps) {
      final List<Map<String, dynamic>> itemMaps = await db.query(
        'transaction_items',
        where: 'transaction_id = ?',
        whereArgs: [map['id']],
      );

      final items = List.generate(
        itemMaps.length,
        (i) => TransactionItem.fromMap(itemMaps[i]),
      );
      transactions.add(TransactionModel.fromMap(map, items: items));
    }
    return transactions;
  }

  Future<int> getTodayRevenue() async {
    final db = await _dbHelper.database;
    final now = DateTime.now();
    final todayStr =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}%';

    final result = await db.rawQuery(
      'SELECT SUM(total_amount) as total FROM transactions WHERE date LIKE ?',
      [todayStr],
    );

    return (result.first['total'] as int?) ?? 0;
  }

  Future<void> deleteAllTransactions() async {
    final db = await _dbHelper.database;
    await db.transaction((txn) async {
      await txn.delete('transaction_items');
      await txn.delete('transactions');
    });
  }
}
