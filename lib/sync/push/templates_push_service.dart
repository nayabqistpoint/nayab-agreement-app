import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../../core/constants/box_names.dart';
import '../../core/database/hive_box_manager.dart';
import '../../core/network/connectivity_service.dart';
import '../../core/services/cloudinary_storage_service.dart';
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
        if (raw is Map && raw['isDeleted'] != true && raw['isSynced'] == false) {
          final docId = key.toString();
          final localPayload = Map<String, dynamic>.from(raw);
          localPayload['id'] = docId;

          final rawB64 = localPayload['base64Pdf']?.toString().trim() ?? '';
          String pdfUrl = localPayload['pdfUrl']?.toString().trim() ?? '';

          // اگر base64Pdf موجود ہے اور ابھی تک https والا pdfUrl نہیں بنا
          if (rawB64.isNotEmpty && !pdfUrl.startsWith('http')) {
            try {
              final cleanB64 = rawB64.contains(',')
                  ? rawB64.split(',').last.trim()
                  : rawB64;
              final bytes = base64Decode(cleanB64);

              if (bytes.isNotEmpty) {
                final safeId = docId.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
                final uploaded = await CloudinaryStorageService.uploadImageBytes(
                  bytes: bytes,
                  fileName: 'template_$safeId.pdf',
                  subFolder: 'templates',
                  customPublicId: 'template_$safeId',
                );
                if (uploaded != null && uploaded.startsWith('http')) {
                  pdfUrl = uploaded;
                  localPayload['pdfUrl'] = pdfUrl;
                }
              }
            } catch (e) {
              debugPrint('❌ TemplatesPushService Base64 decode error ($docId): $e');
            }

            if (!pdfUrl.startsWith('http')) {
              debugPrint('⛔ TemplatesPushService: $docId skipped (Cloudinary pdfUrl missing)');
              continue;
            }
          }

          final syncedAt = TimeStatusService.nowUtcIso();
          localPayload['isSynced'] = true;
          localPayload['syncedAt'] = syncedAt;

          // Firestore پر جانے والے پے لوڈ سے base64Pdf اور ہر data: ویلیو کو سختی سے ہٹا دیں
          final firestorePayload = Map<String, dynamic>.from(localPayload);
          firestorePayload.remove('base64Pdf');
          firestorePayload.removeWhere(
            (k, v) => v is String && v.trim().startsWith('data:'),
          );

          batch.set(
            _firestore.collection(BoxNames.templatesBox).doc(docId),
            firestorePayload,
            SetOptions(merge: true),
          );
          syncedLocal[docId] = localPayload;
          count++;
        }
      }

      if (count > 0) {
        await batch.commit();
        await HiveBoxManager.putBatch(
          boxName: BoxNames.templatesBox,
          entries: syncedLocal,
        );
        debugPrint('✅ TemplatesPushService: $count templates synced (URLs only, no Base64)');
      }
    } catch (e) {
      debugPrint('❌ TemplatesPushService Error: $e');
    }
  }
}
