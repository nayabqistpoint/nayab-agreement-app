import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../../core/constants/box_names.dart';
import '../../core/database/hive_box_manager.dart';
import '../../core/network/connectivity_service.dart';

class CustomersPullService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static Future<void> pullAll() async {
    if (!await ConnectivityService.isOnline) return;
    await _pullCollectionToBox(BoxNames.customersBox);
    await _pullCollectionToBox(BoxNames.customerDealsBox);
  }

  static Future<void> _pullCollectionToBox(String boxName) async {
    try {
      final snap = await _firestore.collection(boxName).get();
      if (snap.docs.isEmpty) return;
      final box = HiveBoxManager.getBox(boxName);
      final Map<String, dynamic> updates = {};
      for (final doc in snap.docs) {
        final cloud = Map<String, dynamic>.from(doc.data());
        cloud['id'] = doc.id;
        cloud['isSynced'] = true;
        final local = box.get(doc.id);
        if (local is Map) {
          if (local['isSynced'] == false) continue;
          final localUp = local['updatedAt']?.toString() ?? '';
          final cloudUp = cloud['updatedAt']?.toString() ?? '';
          if (localUp.isNotEmpty &&
              cloudUp.isNotEmpty &&
              localUp.compareTo(cloudUp) >= 0) {
            continue;
          }
        }
        updates[doc.id] = cloud;
      }
      if (updates.isNotEmpty) {
        await HiveBoxManager.putBatch(boxName: boxName, entries: updates);
        debugPrint('✅ CustomersPullService [$boxName]: ${updates.length} ریکارڈز کلاؤڈ سے آ گئے');
      }
    } catch (e) {
      debugPrint('❌ CustomersPullService Error [$boxName]: $e');
    }
  }
}
