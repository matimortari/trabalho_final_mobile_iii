import 'package:flutter/material.dart';

import '../models/stock_movement.dart';

extension MovementTypeUi on MovementType {
  String get label => switch (this) {
        MovementType.entry => 'Entrada',
        MovementType.exit => 'Saída',
        MovementType.waste => 'Perda',
      };

  IconData get icon => switch (this) {
        MovementType.entry => Icons.add_circle_outline,
        MovementType.exit => Icons.remove_circle_outline,
        MovementType.waste => Icons.delete_outline,
      };

  String get sign => this == MovementType.entry ? '+' : '-';
}
