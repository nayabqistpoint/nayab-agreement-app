import 'package:flutter/foundation.dart';
import 'package:web/web.dart' as web;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../../features/pos_pending_orders/pos_pending_orders_page.dart';
import '../constants/app_colors.dart';

class OrderAlertNotificationService {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static bool _initialized = false;
  static final Set<String> _notifiedOrderIds = {};

  static Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;
    if (kIsWeb) {
      try {
        if (web.Notification.permission == 'default') {
          web.Notification.requestPermission();
        }
      } catch (_) {}
      return;
    }
    try {
      const androidInit =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      const initSettings = InitializationSettings(android: androidInit);
      await _plugin.initialize(
        settings: initSettings,
        onDidReceiveNotificationResponse: (NotificationResponse resp) {
          final payload = resp.payload ?? 'PENDING';
          _openOrdersScreen(payload);
        },
      );
      final androidImpl = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await androidImpl?.requestNotificationsPermission();
    } catch (e) {
      debugPrint('OrderAlertNotificationService init notice: $e');
    }
  }

  static void seedExistingOrderIds(Iterable<String> existingIds) {
    _notifiedOrderIds.addAll(existingIds);
  }

  static void _openOrdersScreen(String filterType) {
    final nav = navigatorKey.currentState;
    if (nav == null) return;
    nav.push(
      MaterialPageRoute(
        builder: (_) => PosPendingOrdersPage(
          initialFilter: filterType == 'CASH' ? 'CASH' : 'PENDING',
        ),
      ),
    );
  }

  static Future<void> notifyNewPosEvent({
    required String orderId,
    required Map<String, dynamic> orderData,
  }) async {
    if (orderId.isEmpty || _notifiedOrderIds.contains(orderId)) return;
    _notifiedOrderIds.add(orderId);

    final status =
        (orderData['status']?.toString() ?? '').trim().toUpperCase();
    final isCash =
        status == 'CASH_SALE_COMPLETED' || orderData['isCashSale'] == true;
    final customer =
        orderData['customerName']?.toString().trim() ?? 'نیا کسٹمر';
    final itemName = orderData['itemName']?.toString().trim() ?? 'آئٹم';
    final total = orderData['totalContractAmount']?.toString() ?? '0';

    final String title = isCash
        ? '💵 نئی نقد فروخت ($orderId)'
        : '🛒 نیا اقساطی آرڈر ($orderId)';
    final String body = isCash
        ? '$customer • $itemName • کل نقد وصولی: Rs. $total'
        : '$customer • $itemName • ٹوٹل پیکج: Rs. $total (معاہدہ تیار کریں)';
    final String targetTab = isCash ? 'CASH' : 'PENDING';

    // سسٹم آواز بجائیں
    try {
      await SystemSound.play(SystemSoundType.alert);
    } catch (_) {}

    // اگر ایپ اس وقت کھلی ہوئی ہے تو فوری بینر دکھائیں
    final ctx = navigatorKey.currentContext;
    if (ctx != null && ctx.mounted) {
      ScaffoldMessenger.of(ctx).showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 6),
          backgroundColor:
              isCash ? const Color(0xFF92400E) : AppColors.primaryEmerald,
          content: Directionality(
            textDirection: TextDirection.rtl,
            child: Text(
              '$title — $body',
              style: const TextStyle(
                fontFamily: 'JameelNoori',
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          action: SnackBarAction(
            label: 'دیکھیں',
            textColor: AppColors.goldHighlight,
            onPressed: () => _openOrdersScreen(targetTab),
          ),
        ),
      );
    }

    if (kIsWeb) {
      try {
        if (web.Notification.permission == 'default') {
          web.Notification.requestPermission();
        }
      } catch (_) {}
      return;
    }

    try {
      const androidDetails = AndroidNotificationDetails(
        'nqp_live_orders_channel',
        'نایاب قسط پوائنٹ لائیو آرڈرز',
        channelDescription: 'نئے اقساطی آرڈرز اور نقد فروخت کی فوری اطلاع',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
      );
      const details = NotificationDetails(android: androidDetails);
      await _plugin.show(
        id: orderId.hashCode & 0x7FFFFFFF,
        title: title,
        body: body,
        notificationDetails: details,
        payload: targetTab,
      );
    } catch (e) {
      debugPrint('Local notification show notice: $e');
    }
  }
}
