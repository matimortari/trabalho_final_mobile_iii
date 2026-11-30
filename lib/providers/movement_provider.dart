import 'package:flutter/foundation.dart';

import '../models/stock_movement.dart';
import '../repositories/movement_repository.dart';
import '../utils/formatters.dart';

class MovementProvider extends ChangeNotifier {
  MovementProvider(this._repository, {required this.onStockChanged});

  final MovementRepository _repository;
  final Future<void> Function() onStockChanged;

  List<StockMovement> _history = [];

  List<StockMovement> get history => _history;

  Future<void> load() async {
    try {
      _history = await _repository.history();
    } catch (_) {
      _history = [];
    }
    notifyListeners();
  }

  Future<List<StockMovement>> forProduct(int productId) => _repository.history(productId: productId);

  /// Retorna null em caso de sucesso ou a mensagem de erro.
  Future<String?> register({
    required int productId,
    required MovementType type,
    required double quantity,
    String? note,
  }) async {
    try {
      await _repository.register(productId: productId, type: type, quantity: quantity, note: note);
      await onStockChanged();
      await load();
      return null;
    } on InsufficientStockException catch (e) {
      return 'Estoque insuficiente. Disponível: ${formatQuantity(e.available)}.';
    }
  }
}
