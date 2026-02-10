import 'package:sqflite/sqflite.dart';
import '../../database/database_helper.dart';
import '../models/cash_mutation.dart';

class CashRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<int> insertMutation(CashMutation mutation) async {
    final db = await _dbHelper.database;
    return await db.insert('cash_mutations', mutation.toMap());
  }

  Future<List<CashMutation>> getAllMutations() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'cash_mutations',
      orderBy: 'date DESC',
    );
    return List.generate(maps.length, (i) => CashMutation.fromMap(maps[i]));
  }

  Future<int> getTotalCashBalance() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> result = await db.rawQuery('''
      SELECT 
        SUM(CASE WHEN type = 'IN' THEN amount ELSE -amount END) as balance 
      FROM cash_mutations
    ''');
    return (result.first['balance'] as num?)?.toInt() ?? 0;
  }

  Future<int> deleteMutation(int id) async {
    final db = await _dbHelper.database;
    return await db.delete('cash_mutations', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteAllMutations() async {
    final db = await _dbHelper.database;
    await db.delete('cash_mutations');
  }
}
