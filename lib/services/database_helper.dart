import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseOpenException implements Exception {
  const DatabaseOpenException([this.message = 'Não foi possível abrir o banco de dados.']);

  final String message;

  @override
  String toString() => message;
}

class DatabaseHelper {
  DatabaseHelper._();

  static final instance = DatabaseHelper._();

  static const _name = 'gondola.db';
  static const _version = 1;

  Database? _db;

  Future<Database> get database async => _db ??= await _open();

  Future<Database> _open() async {
    try {
      final path = join(await getDatabasesPath(), _name);
      return await openDatabase(
        path,
        version: _version,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: _onCreate,
      );
    } catch (_) {
      throw const DatabaseOpenException();
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute("""
CREATE TABLE products (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  barcode TEXT UNIQUE,
  category TEXT NOT NULL,
  unit TEXT NOT NULL,
  quantity REAL NOT NULL DEFAULT 0,
  min_quantity REAL NOT NULL DEFAULT 0,
  cost_cents INTEGER NOT NULL DEFAULT 0,
  expires_at INTEGER,
  created_at INTEGER NOT NULL
)""");
    await db.execute("""
CREATE TABLE stock_movements (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  product_id INTEGER NOT NULL REFERENCES products(id) ON DELETE CASCADE,
  type TEXT NOT NULL CHECK (type IN ('entry', 'exit', 'waste')),
  quantity REAL NOT NULL CHECK (quantity > 0),
  note TEXT,
  created_at INTEGER NOT NULL
)""");
  }
}
