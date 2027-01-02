import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/constants/box_names.dart';
import '../../../core/database/hive_box_manager.dart';
import '../../../core/time/time_status_service.dart';

typedef BinMap = Map<String, dynamic>;
typedef BinList = List<BinMap>;

class RecycleBinService {
  static const int retentionDays = 30;

  static const Map<String, String> trackedBoxes = {
    BoxNames.stockBox: 'اسٹاک',
    BoxNames.customerDealsBox: 'معاہدہ',
    BoxNames.customersBox: 'پروفائل',
    BoxNames.templatesBox: 'ٹیمپلیٹ',
    BoxNames.shopOrdersBox: 'POS آرڈر',
  };

  static int daysRemaining(String? updatedAtIso) {
    if (updatedAtIso == null || updatedAtIso.trim().isEmpty) return retentionDays;
    final deletedAt = DateTime.tryParse(updatedAtIso)?.toUtc();
    if (deletedAt == null) return retentionDays;
    final diff = DateTime.now().toUtc().difference(deletedAt).inDays;
    return (retentionDays - diff).clamp(0, retentionDays);
  }

  static BinList getAllDeletedItems({String categoryFilter = 'ALL'}) {
    final BinList items = [];
    for (final entry in trackedBoxes.entries) {
      final boxName = entry.key;
      if (categoryFilter != 'ALL' && categoryFilter != boxName) continue;
      final box = HiveBoxManager.getBox(boxName);
      for (final key in box.keys) {
        final raw = box.get(key);
        if (raw is! Map) continue;
        final status = (raw['status']?.toString() ?? '').toUpperCase();
        final isSoftDeleted = raw['isDeleted'] == true || status == 'DELETED';
        if (!isSoftDeleted) continue;

        final updated = raw['updatedAt']?.toString() ?? '';
        items.add({
          'boxName': boxName,
          'categoryLabel': entry.value,
          'key': key.toString(),
          'title': _resolveTitle(boxName, raw, key.toString()),
          'subtitle': _resolveSubtitle(boxName, raw),
          'updatedAt': updated,
          'daysLeft': daysRemaining(updated),
        });
      }
    }
    items.sort((a, b) =>
        (b['updatedAt']?.toString() ?? '').compareTo(a['updatedAt']?.toString() ?? ''));
    return items;
  }

  static int totalDeletedCount() => getAllDeletedItems().length;

  static String _resolveTitle(String boxName, Map raw, String key) {
    if (boxName == BoxNames.stockBox) {
      return '${raw['itemName'] ?? 'آئٹم'} ($key)';
    }
    if (boxName == BoxNames.customerDealsBox) {
      return '${raw['customerName'] ?? 'معاہدہ'} — ${raw['mobileModel'] ?? ''}';
    }
    if (boxName == BoxNames.customersBox) {
      return '${raw['fullName'] ?? key} (${raw['role'] ?? 'پروفائل'})';
    }
    if (boxName == BoxNames.templatesBox) {
      return raw['title']?.toString() ?? key;
    }
    return '${raw['customerName'] ?? 'آرڈر'} ($key)';
  }

  static String _resolveSubtitle(String boxName, Map raw) {
    if (boxName == BoxNames.stockBox) {
      final code = (raw['imeiNo']?.toString() ?? '').isNotEmpty
          ? raw['imeiNo']
          : (raw['serialNo'] ?? '');
      return 'IMEI/سیریل: $code  •  فروخت: Rs. ${raw['salePrice'] ?? 0}';
    }
    if (boxName == BoxNames.customerDealsBox) {
      return 'CNIC: ${raw['customerCnic'] ?? ''}  •  کل رقم: Rs. ${raw['totalAmount'] ?? 0}';
    }
    if (boxName == BoxNames.customersBox) {
      return 'CNIC: ${raw['cnic'] ?? ''}  •  فون: ${raw['phone'] ?? ''}';
    }
    if (boxName == BoxNames.templatesBox) {
      return 'پیپر سائز: ${raw['paperSize'] ?? 'Legal'}';
    }
    return '${raw['itemName'] ?? ''}  •  Rs. ${raw['totalContractAmount'] ?? 0}';
  }

  static Future<void> restoreItem(String boxName, String key) async {
    final box = HiveBoxManager.getBox(boxName);
    final raw = box.get(key);
    if (raw is! Map) return;
    final map = BinMap.from(raw);
    map['isDeleted'] = false;
    if ((map['status']?.toString() ?? '').toUpperCase() == 'DELETED') {
      map['status'] = map['isOnOrder'] == true ? 'ON_ORDER' : 'AVAILABLE';
    }
    map['isSynced'] = false;
    map['updatedAt'] = TimeStatusService.nowUtcIso();
    await HiveBoxManager.putBatch(boxName: boxName, entries: {key: map});
  }

  static Future<void> deleteForever(String boxName, String key) async {
    try {
      await FirebaseFirestore.instance.collection(boxName).doc(key).delete();
    } catch (_) {}
    await HiveBoxManager.deleteKey(boxName: boxName, key: key);
  }

  static Future<int> autoPurgeExpired() async {
    int purged = 0;
    final all = getAllDeletedItems();
    for (final item in all) {
      final left = (item['daysLeft'] as num?)?.toInt() ?? retentionDays;
      if (left <= 0) {
        await deleteForever(item['boxName'].toString(), item['key'].toString());
        purged++;
      }
    }
    return purged;
  }

  static Future<int> emptyRecycleBin() async {
    final all = getAllDeletedItems();
    for (final item in all) {
      await deleteForever(item['boxName'].toString(), item['key'].toString());
    }
    return all.length;
  }
}
