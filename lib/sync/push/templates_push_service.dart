import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../../core/constants/box_names.dart';
import '../../core/database/hive_box_manager.dart';
import '../../core/network/connectivity_service.dart';
import '../../core/time/time_status_service.dart';

class TemplatesPushService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static Future<void> pushUnsynced() async {
    if (!await ConnectivityService.isOnline) return;
    try {
      final box = HiveBoxManager.getBox(BoxNames.templatesBox);
      final WriteBatch batch = _firestore.batch();
      final Map<String, dynamic> syncedLocal = {};
      int count = 0;

      for (final key in box.keys) {
        final raw = box.get(key);
        if (raw is Map && raw['isSynced'] == false) {
          final docId = key.toString();
          final payload = Map<String, dynamic>.from(raw);
          payload['id'] = docId;
          payload['isSynced'] = true;
          payload['syncedAt'] = TimeStatusService.nowUtcIso();
          batch.set(
            _firestore.collection(BoxNames.templatesBox).doc(docId),
            payload,
            SetOptions(merge: true),
          );
          syncedLocal[docId] = payload;
          count++;
        }
      }

      if (count > 0) {
        await batch.commit();
        await HiveBoxManager.putBatch(
          boxName: BoxNames.templatesBox,
          entries: syncedLocal,
        );
        debugPrint('✅ TemplatesPushService: $count templates synced to Firestore');
      }
    } catch (e) {
      debugPrint('❌ TemplatesPushService Error: $e');
    }
  }
}
