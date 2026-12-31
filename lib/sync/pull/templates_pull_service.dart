import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../../core/constants/box_names.dart';
import '../../core/database/hive_box_manager.dart';
import '../../core/network/connectivity_service.dart';

class TemplatesPullService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static Future<void> pullAll() async {
    if (!await ConnectivityService.isOnline) return;
    try {
      final snap = await _firestore.collection(BoxNames.templatesBox).get();
      if (snap.docs.isEmpty) return;
      final box = HiveBoxManager.getBox(BoxNames.templatesBox);
      final Map<String, dynamic> updates = {};

      for (final doc in snap.docs) {
        final raw = doc.data();
        final cloud = Map<String, dynamic>.from(raw);
        cloud['id'] = doc.id;
        cloud['isSynced'] = true;
        final local = box.get(doc.id);
        if (local is Map && local['isSynced'] == false) continue;
        updates[doc.id] = cloud;
      }

      if (updates.isNotEmpty) {
        await HiveBoxManager.putBatch(
          boxName: BoxNames.templatesBox,
          entries: updates,
        );
      }
    } catch (e) {
      debugPrint('❌ TemplatesPullService Error: $e');
    }
  }
}
