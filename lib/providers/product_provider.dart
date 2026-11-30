import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

import '../models/product.dart';
import '../repositories/product_repository.dart';
import '../services/notification_service.dart';

class ProductProvider extends ChangeNotifier {
  ProductProvider(this._repository, {NotificationService? notifications})
      : _notifications = notifications ?? NotificationService.instance;

  final ProductRepository _repository;
  final NotificationService _notifications;

  List<Product> _items = [];
  String _query = '';
  bool _onlyLow = false;
  bool _loading = false;
  String? _error;

  bool get loading => _loading;
  bool get onlyLow => _onlyLow;
  String? get error => _error;
  List<Product> get all => _items;
  List<Product> get lowStock => _items.where((p) => p.isLow).toList();

  List<Product> get expiringSoon {
    final limit = DateTime.now().add(const Duration(days: 3));
    return _items.where((p) => p.expiresAt != null && p.expiresAt!.isBefore(limit)).toList()
      ..sort((a, b) => a.expiresAt!.compareTo(b.expiresAt!));
  }

  List<Product> get filtered {
    final q = _query.toLowerCase();
    return _items.where((p) {
      if (_onlyLow && !p.isLow) return false;
      if (q.isEmpty) return true;
      return p.name.toLowerCase().contains(q) || (p.barcode?.contains(q) ?? false);
    }).toList();
  }

  Product? byId(int id) => _items.where((p) => p.id == id).firstOrNull;

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _items = await _repository.getAll();
    } catch (_) {
      _items = [];
      _error = 'Não foi possível abrir o banco de dados. Tente novamente.';
    }
    if (_error == null) {
      try {
        await _notifications.syncAlerts(lowStock: lowStock, expiringSoon: expiringSoon);
      } catch (_) {}
    }
    _loading = false;
    notifyListeners();
  }

  void search(String value) {
    _query = value;
    notifyListeners();
  }

  void toggleOnlyLow() {
    _onlyLow = !_onlyLow;
    notifyListeners();
  }

  /// Retorna null em caso de sucesso ou a mensagem de erro.
  Future<String?> save(Product product) async {
    try {
      if (product.id == null) {
        await _repository.insert(product);
      } else {
        await _repository.update(product);
      }
      await load();
      return null;
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) return 'Já existe um produto com esse código de barras.';
      return 'Erro ao salvar o produto.';
    }
  }

  Future<void> remove(int id) async {
    await _repository.delete(id);
    await load();
  }
}
