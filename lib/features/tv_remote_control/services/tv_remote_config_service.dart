import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/constants/box_names.dart';
import '../../../core/database/hive_box_manager.dart';
import '../../../core/network/connectivity_service.dart';
import '../../../core/time/time_status_service.dart';

typedef TvConfigMap = Map<String, dynamic>;
typedef VoiceItemMap = Map<String, String>;

class TvRemoteConfigService {
  static const String collectionName = 'showroom_tv_config';
  static const String docId = 'live_settings';
  static const String localKey = 'showroom_tv_live_settings';

  static TvConfigMap getDefaults() {
    return {
      'shopPhone': '03012700351',
      'slideDurationSeconds': 30,
      'sortDescending': false,
      'waitFullScroll': true,
      'enableBudgetFinder': true,
      'enableVoiceTts': false,
      'forceFullscreenAd': false,
      'enableAutoAdBreak': true,
      'fullscreenAdTitle':
          'اپنا پرانا موبائل دیں اور آسان ماہانہ اقساط پر نیا اسمارٹ فون لے جائیں!',
      'fullscreenAdSubtitle':
          'کیٹیگری A، B اور C میں کم سے کم ماہانہ قسط والے پلانز • فوری ڈلیوری',
      'offerCountdownLabel': 'مفت گفٹ آفر ختم ہونے میں:',
      'tickerAnnouncements': [
        'نایاب قسط پوائنٹ حاصل پور — صرف اصل شناختی کارڈ اور ایک ضامن پر فوری موبائل حاصل کریں',
        'پرانا موبائل دیں اور آسان ماہانہ اقساط پر نیا اسمارٹ فون لے جائیں',
        'بغیر کسی پوشیدہ کٹوتی کے شفاف معاہدہ اور فوری ڈیوائس ایکٹیویشن',
      ],
      'trustDeals': [
        'حاصل پور کا بااعتماد ادارہ • صرف اصل شناختی کارڈ اور ایک ضامن پر فوری منظوری',
        '100% اوریجنل باکس پیک اسمارٹ فونز • آفیشل وارنٹی اور فوری ڈلیوری',
        'پرانا موبائل ایکسچینج سہولت • بغیر ایڈوانس اور آسان ماہانہ اقساطی پیکجز',
      ],
      'hiddenItemIds': <String>[],
      'voiceAnnouncements': [
        {
          'tag': 'خودکار خوش آمدید اعلان',
          'title': 'نایاب قسط پوائنٹ میں خوش آمدید!',
          'script':
              'السلام علیکم! نایاب قسط پوائنٹ میں خوش آمدید۔ اب اپنا پسندیدہ اسمارٹ فون آسان ماہانہ اقساطی پیکجز میں سے اپنی مرضی کے ایڈوانس یا بغیر ایڈوانس حاصل کریں۔',
        },
        {
          'tag': 'پیکجز کی وضاحت (گائیڈ)',
          'title': 'کم سے کم ماہانہ قسط کی سہولت',
          'script':
              'اسکرین پر موجود کیٹیگری A، B اور C میں اپنے ماہانہ بجٹ کے مطابق موبائل منتخب کریں—صرف اصل شناختی کارڈ اور ایک ضامن پر فوری ڈلیوری!',
        },
        {
          'tag': 'اسپیشل اشتہار (کمرشل ایڈ)',
          'title': 'پرانا موبائل ایکسچینج + مفت گفٹ آفر',
          'script':
              'اپنا پرانا اسمارٹ فون بطور ایڈوانس جمع کروائیں اور نیا باکس پیک موبائل آسان ماہانہ اقساط پر لے جائیں۔ آج بکنگ پر پاؤچ اور پروٹیکٹر بالکل مفت!',
        },
      ],
    };
  }

  static TvConfigMap getLocalConfig() {
    final defaults = getDefaults();
    try {
      final box = HiveBoxManager.getBox(BoxNames.appConfigBox);
      final raw = box.get(localKey);
      if (raw is Map) {
        return {
          ...defaults,
          ...TvConfigMap.from(raw),
        };
      }
    } catch (_) {}
    return defaults;
  }

  static Future<TvConfigMap> fetchAndSyncFromCloud() async {
    final local = getLocalConfig();
    try {
      if (!await ConnectivityService.isOnline) return local;
      final snap = await FirebaseFirestore.instance
          .collection(collectionName)
          .doc(docId)
          .get()
          .timeout(const Duration(seconds: 6));
      if (snap.exists && snap.data() != null) {
        final merged = {
          ...local,
          ...TvConfigMap.from(snap.data()!),
          'id': docId,
          'isSynced': true,
        };
        await HiveBoxManager.putBatch(
          boxName: BoxNames.appConfigBox,
          entries: {localKey: merged},
        );
        return merged;
      }
    } catch (_) {}
    return local;
  }

  static Future<bool> saveAndPushConfig(TvConfigMap updated) async {
    final now = TimeStatusService.nowUtcIso();
    final current = getLocalConfig();
    final TvConfigMap payload = {
      ...current,
      ...updated,
      'id': docId,
      'updatedAt': now,
      'isSynced': false,
    };
    try {
      await HiveBoxManager.putBatch(
        boxName: BoxNames.appConfigBox,
        entries: {localKey: payload},
      );
      if (await ConnectivityService.isOnline) {
        final cloudPayload = TvConfigMap.from(payload)..['isSynced'] = true;
        await FirebaseFirestore.instance
            .collection(collectionName)
            .doc(docId)
            .set(cloudPayload, SetOptions(merge: true))
            .timeout(const Duration(seconds: 8));
        await HiveBoxManager.putBatch(
          boxName: BoxNames.appConfigBox,
          entries: {localKey: cloudPayload},
        );
      }
      return true;
    } catch (_) {
      return false;
    }
  }
}