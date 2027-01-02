import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../../core/constants/box_names.dart';
import '../../core/database/hive_box_manager.dart';
import '../../core/services/order_alert_notification_service.dart';

class PosLivePullService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final List<StreamSubscription> _subscriptions = [];
  static bool _initialOrdersSeeded = false;

  static void startRealtimeListeners() {
    stopListeners();
    for (final boxName in [
      BoxNames.appConfigBox,
      BoxNames.stockBox,
      BoxNames.shopOrdersBox,
      BoxNames.tagsBox,
      BoxNames.posDevicesBox,
    ]) {
      _subscriptions.add(
        _firestore.collection(boxName).snapshots().listen(
          (snapshot) => _mirrorSnapshotToHive(boxName, snapshot),
          onError: (e) => debugPrint('LivePull Error [$boxName]: $e'),
        ),
      );
    }
  }

  static Future<void> _mirrorSnapshotToHive(
    String boxName,
    QuerySnapshot snapshot,
  ) async {
    if (snapshot.docs.isEmpty) return;
    final box = HiveBoxManager.getBox(boxName);
    final Map<String, dynamic> updates = {};

    if (boxName == BoxNames.shopOrdersBox && !_initialOrdersSeeded) {
      _initialOrdersSeeded = true;
      OrderAlertNotificationService.seedExistingOrderIds(
        snapshot.docs.map((d) => d.id),
      );
    }

    for (final doc in snapshot.docs) {
      final rawData = doc.data();
      if (rawData is! Map) continue;
      final cloudData = Map<String, dynamic>.from(rawData);
      cloudData['id'] = doc.id;
      cloudData['isSynced'] = true;

      if (boxName == BoxNames.shopOrdersBox &&
          cloudData['isDeleted'] != true &&
          !box.containsKey(doc.id)) {
        final st =
            (cloudData['status']?.toString() ?? '').trim().toUpperCase();
        if (st == 'PENDING_AGREEMENT' ||
            st == 'CASH_SALE_COMPLETED' ||
            cloudData['isCashSale'] == true) {
          OrderAlertNotificationService.notifyNewPosEvent(
            orderId: doc.id,
            orderData: cloudData,
          );
        }
      }

      final localRaw = box.get(doc.id);
      if (localRaw is Map) {
        if (localRaw['isSynced'] == false) continue;
        if (boxName == BoxNames.stockBox && localRaw['images'] is List) {
          final hasPendingLocalImg = (localRaw['images'] as List)
              .any((e) => e.toString().isNotEmpty && !e.toString().startsWith('http'));
          if (hasPendingLocalImg) continue;
        }
        final localUpdated = localRaw['updatedAt']?.toString() ?? '';
        final cloudUpdated = cloudData['updatedAt']?.toString() ?? '';
        if (localUpdated.isNotEmpty &&
            cloudUpdated.isNotEmpty &&
            localUpdated.compareTo(cloudUpdated) >= 0) {
          continue;
        }
      }
      updates[doc.id] = cloudData;
    }
    if (updates.isNotEmpty) {
      await HiveBoxManager.putBatch(boxName: boxName, entries: updates);
    }
  }

  static void stopListeners() {
    for (final sub in _subscriptions) {
      sub.cancel();
    }
    _subscriptions.clear();
  }
}