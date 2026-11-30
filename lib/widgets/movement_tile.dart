import 'package:flutter/material.dart';

import '../models/stock_movement.dart';
import '../utils/formatters.dart';
import '../utils/movement_ui.dart';

class MovementTile extends StatelessWidget {
  const MovementTile({super.key, required this.movement, this.showProduct = false});

  final StockMovement movement;
  final bool showProduct;

  @override
  Widget build(BuildContext context) {
    final m = movement;
    final details = [formatDateTime(m.createdAt), if (m.note != null) m.note!].join(' · ');
    return ListTile(
      leading: Icon(m.type.icon),
      title: Text(showProduct ? m.productName ?? 'Produto removido' : m.type.label),
      subtitle: Text(showProduct ? '${m.type.label} · $details' : details),
      trailing: Text(
        '${m.type.sign}${formatQuantity(m.quantity)}',
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
    );
  }
}
