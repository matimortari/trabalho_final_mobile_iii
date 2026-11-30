import '../models/stock_movement.dart';
import '../services/database_helper.dart';

class InsufficientStockException implements Exception {
  const InsufficientStockException(this.available);

  final double available;
}

class MovementRepository {
  MovementRepository([DatabaseHelper? helper]) : _helper = helper ?? DatabaseHelper.instance;

  final DatabaseHelper _helper;

  double _round(double value) => (value * 1000).round() / 1000;

  Future<void> register({
    required int productId,
    required MovementType type,
    required double quantity,
    String? note,
  }) async {
    final db = await _helper.database;
    await db.transaction((txn) async {
      final rows = await txn.query('products', columns: ['quantity'], where: 'id = ?', whereArgs: [productId]);
      final current = (rows.first['quantity'] as num).toDouble();
      final next = _round(type == MovementType.entry ? current + quantity : current - quantity);
      if (next < 0) throw InsufficientStockException(current);
      await txn.update('products', {'quantity': next}, where: 'id = ?', whereArgs: [productId]);
      await txn.insert('stock_movements', {
        'product_id': productId,
        'type': type.name,
        'quantity': quantity,
        'note': note,
        'created_at': DateTime.now().millisecondsSinceEpoch,
      });
    });
  }

  Future<List<StockMovement>> history({int? productId, int limit = 100}) async {
    final db = await _helper.database;
    final rows = await db.rawQuery(
      """
SELECT m.*, p.name AS product_name FROM stock_movements m
JOIN products p ON p.id = m.product_id
${productId == null ? '' : 'WHERE m.product_id = ?'}
ORDER BY m.created_at DESC, m.id DESC LIMIT ?""",
      [?productId, limit],
    );
    return rows.map(StockMovement.fromMap).toList();
  }
}
