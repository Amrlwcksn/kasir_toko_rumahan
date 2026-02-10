import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  static Database? _database;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await databaseFactory.getDatabasesPath();
    final path = join(
      dbPath,
      'kasir_app.db',
    ); // Forced fresh start for schema v2

    return await databaseFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 2,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      ),
    );
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Create cash_mutations table if it doesn't exist (Upgrade from v1)
      await db.execute('''
        CREATE TABLE IF NOT EXISTS cash_mutations (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          amount INTEGER,
          type TEXT,
          category TEXT,
          note TEXT,
          date TEXT
        )
      ''');
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    // Table: products
    await db.execute('''
      CREATE TABLE IF NOT EXISTS products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        code TEXT UNIQUE,
        name TEXT,
        price INTEGER,
        stock INTEGER,
        created_at TEXT,
        updated_at TEXT
      )
    ''');

    // Table: transactions
    await db.execute('''
      CREATE TABLE IF NOT EXISTS transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        invoice_number TEXT UNIQUE,
        date TEXT,
        total_amount INTEGER,
        payment_amount INTEGER,
        change_amount INTEGER,
        payment_method TEXT
      )
    ''');

    // Table: transaction_items
    await db.execute('''
      CREATE TABLE IF NOT EXISTS transaction_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        transaction_id INTEGER,
        product_id INTEGER,
        product_name_snapshot TEXT,
        price_snapshot INTEGER,
        qty INTEGER,
        subtotal INTEGER,
        FOREIGN KEY (transaction_id) REFERENCES transactions (id) ON DELETE CASCADE,
        FOREIGN KEY (product_id) REFERENCES products (id) ON DELETE SET NULL
      )
    ''');

    // Table: stock_movements
    await db.execute('''
      CREATE TABLE IF NOT EXISTS stock_movements (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        product_id INTEGER,
        type TEXT,
        qty INTEGER,
        reference TEXT,
        date TEXT,
        FOREIGN KEY (product_id) REFERENCES products (id) ON DELETE CASCADE
      )
    ''');

    // Table: cash_mutations
    await db.execute('''
      CREATE TABLE IF NOT EXISTS cash_mutations (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        amount INTEGER,
        type TEXT, -- IN / OUT
        category TEXT, -- MODAL, SALE, EXPENSE, MANUAL
        note TEXT,
        date TEXT
      )
    ''');
  }
}
