class Product {
  const Product({
    this.id,
    required this.name,
    this.barcode,
    required this.category,
    required this.unit,
    this.quantity = 0,
    this.minQuantity = 0,
    this.costCents = 0,
    this.expiresAt,
    required this.createdAt,
  });

  final int? id;
  final String name;
  final String? barcode;
  final String category;
  final String unit;
  final double quantity;
  final double minQuantity;
  final int costCents;
  final DateTime? expiresAt;
  final DateTime createdAt;

  bool get isLow => minQuantity > 0 && quantity <= minQuantity;

  factory Product.fromMap(Map<String, Object?> map) => Product(
        id: map['id'] as int,
        name: map['name'] as String,
        barcode: map['barcode'] as String?,
        category: map['category'] as String,
        unit: map['unit'] as String,
        quantity: (map['quantity'] as num).toDouble(),
        minQuantity: (map['min_quantity'] as num).toDouble(),
        costCents: map['cost_cents'] as int,
        expiresAt: switch (map['expires_at']) {
          final int ms => DateTime.fromMillisecondsSinceEpoch(ms),
          _ => null,
        },
        createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'barcode': barcode,
        'category': category,
        'unit': unit,
        'quantity': quantity,
        'min_quantity': minQuantity,
        'cost_cents': costCents,
        'expires_at': expiresAt?.millisecondsSinceEpoch,
        'created_at': createdAt.millisecondsSinceEpoch,
      };
}
