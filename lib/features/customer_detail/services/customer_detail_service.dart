import '../../../core/constants/box_names.dart';
import '../../../core/database/hive_box_manager.dart';
import '../../../core/models/customer_deal_model.dart';
import '../../../core/models/customer_profile_model.dart';
import '../../../core/time/time_status_service.dart';

typedef DetailMap = Map<String, dynamic>;
typedef DetailList = List<DetailMap>;

class CustomerDetailService {
  static CustomerProfileModel? getProfileById(String customerId) {
    final box = HiveBoxManager.getBox(BoxNames.customersBox);
    final raw = box.get(customerId);
    if (raw is Map) {
      final profile = CustomerProfileModel.fromMap(Map<String, dynamic>.from(raw));
      if (!profile.isDeleted) return profile;
    }
    return null;
  }

  static List<CustomerDealModel> getDealsByCnic(String cnic) {
    final cleanCnic = cnic.replaceAll('-', '').trim();
    if (cleanCnic.isEmpty) return [];
    final box = HiveBoxManager.getBox(BoxNames.customerDealsBox);
    final List<CustomerDealModel> deals = [];
    for (final key in box.keys) {
      final raw = box.get(key);
      if (raw is Map) {
        final deal = CustomerDealModel.fromMap(raw);
        if (deal.isDeleted) continue;
        final custCnic = deal.customerCnic.replaceAll('-', '').trim();
        final guarCnic = (deal.snapshotFieldValues['ضامن شناختی کارڈ'] ?? '')
            .replaceAll('-', '')
            .trim();
        if (custCnic == cleanCnic || guarCnic == cleanCnic) {
          deals.add(deal);
        }
      }
    }
    deals.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return deals;
  }

    static DetailList getStockItemsBySupplier(CustomerProfileModel supplier) {
    final stockBox = HiveBoxManager.getBox(BoxNames.stockBox);
    final nameQ = supplier.fullName.trim().toLowerCase();
    final phoneQ = supplier.phone.replaceAll(RegExp(r'[^0-9]'), '').trim();
    final DetailList result = [];

    for (final key in stockBox.keys) {
      final raw = stockBox.get(key);
      if (raw is! Map) continue;
      final item = Map<String, dynamic>.from(raw);
      if (item['isDeleted'] == true) continue;
      final sInfo = (item['supplierInfo']?.toString() ?? '').trim();
      if (sInfo.isEmpty) continue;
      final sLower = sInfo.toLowerCase();
      final sDigits = sInfo.replaceAll(RegExp(r'[^0-9]'), '');

      final bool matchPhone = phoneQ.isNotEmpty && sDigits.contains(phoneQ);
      final bool matchName = nameQ.isNotEmpty && sLower.contains(nameQ);
      if (matchPhone || matchName) {
        item['id'] = item['id']?.toString() ?? key.toString();
        result.add(item);
      }
    }
    final seenIds = result.map((e) => e['id']?.toString() ?? '').toSet();
    final dealsBox = HiveBoxManager.getBox(BoxNames.customerDealsBox);
    for (final key in dealsBox.keys) {
      final rawDeal = dealsBox.get(key);
      if (rawDeal is! Map) continue;
      final deal = CustomerDealModel.fromMap(rawDeal);
      if (deal.isDeleted) continue;
      for (final st in deal.rawStockSnapshots) {
        final sid = st['id']?.toString() ?? st['stockId']?.toString() ?? '';
        if (sid.isNotEmpty && seenIds.contains(sid)) continue;
        final sInfo = (st['supplierInfo']?.toString() ?? '').trim();
        if (sInfo.isEmpty) continue;
        final sLower = sInfo.toLowerCase();
        final sDigits = sInfo.replaceAll(RegExp(r'[^0-9]'), '');
        final bool matchPhone = phoneQ.isNotEmpty && sDigits.contains(phoneQ);
        final bool matchName = nameQ.isNotEmpty && sLower.contains(nameQ);
        if (matchPhone || matchName) {
          final copy = DetailMap.from(st);
          copy['id'] = sid;
          result.add(copy);
          if (sid.isNotEmpty) seenIds.add(sid);
        }
      }
    }
    result.sort((a, b) => (b['updatedAt']?.toString() ?? '').compareTo(a['updatedAt']?.toString() ?? ''));
    return result;
  }

  static Future<void> deleteSingleDeal(String dealId) async {
    final box = HiveBoxManager.getBox(BoxNames.customerDealsBox);
    final raw = box.get(dealId);
    if (raw is Map) {
      final map = Map<String, dynamic>.from(raw);
      map['isDeleted'] = true;
      map['isSynced'] = false;
      map['updatedAt'] = TimeStatusService.nowUtcIso();
      await HiveBoxManager.putBatch(
        boxName: BoxNames.customerDealsBox,
        entries: {dealId: map},
      );
    }
  }

  static Future<void> deleteProfileAndDeals(String customerId, String cnic) async {
    final now = TimeStatusService.nowUtcIso();
    final custBox = HiveBoxManager.getBox(BoxNames.customersBox);
    final rawCust = custBox.get(customerId);
    if (rawCust is Map) {
      final map = Map<String, dynamic>.from(rawCust);
      map['isDeleted'] = true;
      map['isSynced'] = false;
      map['updatedAt'] = now;
      await HiveBoxManager.putBatch(
        boxName: BoxNames.customersBox,
        entries: {customerId: map},
      );
    }
    final cleanCnic = cnic.replaceAll('-', '').trim();
    final dealsBox = HiveBoxManager.getBox(BoxNames.customerDealsBox);
    final Map<String, dynamic> dealUpdates = {};
    for (final key in dealsBox.keys) {
      final rawDeal = dealsBox.get(key);
      if (rawDeal is Map) {
        final dMap = Map<String, dynamic>.from(rawDeal);
        final dCnic = (dMap['customerCnic']?.toString() ?? '').replaceAll('-', '').trim();
        if (dCnic == cleanCnic) {
          dMap['isDeleted'] = true;
          dMap['isSynced'] = false;
          dMap['updatedAt'] = now;
          dealUpdates[key.toString()] = dMap;
        }
      }
    }
    if (dealUpdates.isNotEmpty) {
      await HiveBoxManager.putBatch(
        boxName: BoxNames.customerDealsBox,
        entries: dealUpdates,
      );
    }
  }

  static Future<void> loadDealIntoDraft(
    CustomerDealModel deal, {
    bool asLegalNotice = false,
  }) async {
    final fields = Map<String, String>.from(deal.snapshotFieldValues);
    if (deal.rawOrderSnapshot.isNotEmpty) {
      final translated = Map<String, dynamic>.from(deal.rawOrderSnapshot);
      translated.forEach((k, v) {
        if (v != null && v is! List && v is! Map) {
          final valStr = v.toString().trim();
          if (valStr.isNotEmpty && valStr != 'null') {
            fields.putIfAbsent(k.toString(), () => valStr);
          }
        }
      });
    }
    fields['تاریخ ڈیل'] = deal.createdAt.split('T').first;
    // Clear previous counter draft fields first so every loaded deal starts from zero stage
    final Map<String, dynamic> draftEntries = {
      'fieldValues': Map<String, String>.from(fields),
      'customerCnic': deal.customerCnic,
      'phone': deal.snapshotFieldValues['رابطہ نمبر'] ?? '',
      'activePosOrderId': null,
      'updatedAt': TimeStatusService.nowUtcIso(),
      'isSynced': false,
    };
    if (asLegalNotice) {
      fields['بقایا اقساط کا نوٹس'] =
          'آپ کے ذمہ نایاب قسط پوائنٹ کی واجب الادا اقساط فوری ادا کریں۔';
      draftEntries['selectedTemplateTitle'] = 'قانونی نوٹس اقساط';
      draftEntries['paperSize'] = 'Legal';
      draftEntries['fontSize'] = 14.0;
    }
    await HiveBoxManager.getBox(BoxNames.agreementDraftBox).clear();
    await HiveBoxManager.putBatch(
      boxName: BoxNames.agreementDraftBox,
      entries: draftEntries,
    );
  }
}

