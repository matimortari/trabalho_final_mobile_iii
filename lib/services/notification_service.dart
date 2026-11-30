import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../models/product.dart';
import '../utils/formatters.dart';

class NotificationService {
  NotificationService._();

  static final instance = NotificationService._();

  static const _lowId = 1;
  static const _expiryId = 2;
  static const _channelId = 'gondola_alerts';

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;
  String? _lastLowKey;
  String? _lastExpiryKey;

  Future<void> init() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    await _plugin.initialize(const InitializationSettings(android: android));
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        _channelId,
        'Alertas de estoque',
        description: 'Estoque baixo e produtos perto do vencimento',
        importance: Importance.high,
      ),
    );
    await androidPlugin?.requestNotificationsPermission();
    _ready = true;
  }

  Future<void> syncAlerts({
    required List<Product> lowStock,
    required List<Product> expiringSoon,
  }) async {
    if (!_ready) return;
    await _sync(
      id: _lowId,
      key: _key(lowStock),
      lastKey: _lastLowKey,
      setLast: (v) => _lastLowKey = v,
      title: 'Estoque baixo',
      emptyCancel: lowStock.isEmpty,
      body: () {
        final names = lowStock.take(3).map((p) => p.name).join(', ');
        final extra = lowStock.length > 3 ? ' e mais ${lowStock.length - 3}' : '';
        return '${lowStock.length} produto(s): $names$extra';
      },
    );
    await _sync(
      id: _expiryId,
      key: _key(expiringSoon),
      lastKey: _lastExpiryKey,
      setLast: (v) => _lastExpiryKey = v,
      title: 'Validade próxima',
      emptyCancel: expiringSoon.isEmpty,
      body: () {
        final sample = expiringSoon.take(3).map((p) {
          final date = p.expiresAt == null ? '' : ' (${formatDate(p.expiresAt!)})';
          return '${p.name}$date';
        }).join(', ');
        final extra = expiringSoon.length > 3 ? ' e mais ${expiringSoon.length - 3}' : '';
        return '${expiringSoon.length} produto(s): $sample$extra';
      },
    );
  }

  String _key(List<Product> items) =>
      items.map((p) => '${p.id}:${p.expiresAt?.millisecondsSinceEpoch ?? 0}').join('|');

  Future<void> _sync({
    required int id,
    required String key,
    required String? lastKey,
    required void Function(String?) setLast,
    required String title,
    required bool emptyCancel,
    required String Function() body,
  }) async {
    if (emptyCancel) {
      if (lastKey != null) await _plugin.cancel(id);
      setLast(null);
      return;
    }
    if (key == lastKey) return;
    setLast(key);
    await _plugin.show(
      id,
      title,
      body(),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          'Alertas de estoque',
          channelDescription: 'Estoque baixo e produtos perto do vencimento',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
    );
  }
}
