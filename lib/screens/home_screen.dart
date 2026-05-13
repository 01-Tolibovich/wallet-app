import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/transaction.dart' as model;

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._private();
  static Database? _database;
  DatabaseHelper._private();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('wallet.db');
    return _database!;
  }

  Future<Database> _initDB(String file) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, file);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        amount REAL NOT NULL,
        date TEXT NOT NULL,
        isExpense INTEGER NOT NULL,
        category TEXT NOT NULL
      )
    ''');
  }

  Future<int> insert(Transaction t) async {
    // Error: The name 'Transaction' is defined in the libraries 'package:sqflite_common/sqlite_api.dart (via package:sqflite/sqflite.dart)' and 'package:wallet_app/models/transaction.dart'. Try using 'as prefix' for one of the import directives, or hiding the name from all but one of the imports.
    final db = await database;
    return await db.insert('transactions', t.toMap());
  }

  Future<List<Transaction>> getAll() async {
    // Error: The name 'Transaction' is defined in the libraries 'package:sqflite_common/sqlite_api.dart (via package:sqflite/sqflite.dart)' and 'package:wallet_app/models/transaction.dart'. Try using 'as prefix' for one of the import directives, or hiding the name from all but one of the imports.
    final db = await database;
    final maps = await db.query('transactions', orderBy: 'date DESC');
    // Явно указываем тип: List<Transaction>
    return List<Transaction>.from(
      maps.map((e) => Transaction.fromMap(e)),
    ); // Error: The name 'Transaction' is defined in the libraries 'package:sqflite_common/sqlite_api.dart (via package:sqflite/sqflite.dart)' and 'package:wallet_app/models/transaction.dart'. Try using 'as prefix' for one of the import directives, or hiding the name from all but one of the imports.
  }

  Future<int> delete(int id) async {
    final db = await database;
    return await db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }
}
