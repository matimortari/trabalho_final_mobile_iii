enum MovementType { entry, exit, waste }

class StockMovement {
  const StockMovement({
    this.id,
    required this.productId,
    required this.type,
    required this.quantity,
    this.note,
    required this.createdAt,
    this.productName,
  });

  final int? id;
  final int productId;
  final MovementType type;
  final double quantity;
  final String? note;
  final DateTime createdAt;
  final String? productName;

  factory StockMovement.fromMap(Map<String, Object?> map) => StockMovement(
        id: map['id'] as int,
        productId: map['product_id'] as int,
        type: MovementType.values.byName(map['type'] as String),
        quantity: (map['quantity'] as num).toDouble(),
        note: map['note'] as String?,
        createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
        productName: map['product_name'] as String?,
      );
}
