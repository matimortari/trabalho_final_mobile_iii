import '../models/product.dart';
import '../models/stock_movement.dart';
import '../services/database_helper.dart';

class ProductRepository {
  ProductRepository([DatabaseHelper? helper]) : _helper = helper ?? DatabaseHelper.instance;

  final DatabaseHelper _helper;

  Future<List<Product>> getAll() async {
    final db = await _helper.database;
    final rows = await db.query('products', orderBy: 'name COLLATE NOCASE');
    return rows.map(Product.fromMap).toList();
  }

  Future<Product?> findByBarcode(String barcode) async {
    final db = await _helper.database;
    final rows = await db.query('products', where: 'barcode = ?', whereArgs: [barcode], limit: 1);
    return rows.isEmpty ? null : Product.fromMap(rows.first);
  }

  Future<int> insert(Product product) async {
    final db = await _helper.database;
    return db.transaction((txn) async {
      final id = await txn.insert('products', product.toMap());
      if (product.quantity > 0) {
        await txn.insert('stock_movements', {
          'product_id': id,
          'type': MovementType.entry.name,
          'quantity': product.quantity,
          'note': 'Estoque inicial',
          'created_at': DateTime.now().millisecondsSinceEpoch,
        });
      }
      return id;
    });
  }

  Future<void> update(Product product) async {
    final db = await _helper.database;
    await db.update(
      'products',
      product.toMap()..remove('quantity'),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  Future<void> delete(int id) async {
    final db = await _helper.database;
    await db.delete('products', where: 'id = ?', whereArgs: [id]);
  }
}
