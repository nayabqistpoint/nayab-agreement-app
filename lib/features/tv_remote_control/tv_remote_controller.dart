import 'dart:core' as core;
import 'package:flutter/material.dart';
import '../../core/constants/box_names.dart';
import '../../core/database/hive_box_manager.dart';
import 'services/tv_remote_config_service.dart';

typedef StockRecordMap = core.Map<core.String, core.dynamic>;
typedef StockRecordList = core.List<StockRecordMap>;

class TvRemoteController extends ChangeNotifier {
  core.int selectedTabIndex = 0;
  core.bool isLoading = true;
  core.bool isSaving = false;
  core.String? statusMessage;
  core.bool isStatusError = false;

  late final TextEditingController shopPhoneCtrl;
  late final TextEditingController slideSecondsCtrl;
  late final TextEditingController countdownLabelCtrl;
  late final TextEditingController adTitleCtrl;
  late final TextEditingController adSubtitleCtrl;

  core.bool enableBudgetFinder = true;
  core.bool enableVoiceTts = false;
  core.bool forceFullscreenAd = false;
  core.bool enableAutoAdBreak = true;
  core.bool sortDescending = false;
  core.bool waitFullScroll = true;

  core.List<core.String> tickerAnnouncements = [];
  core.List<core.String> trustDeals = [];
  core.List<VoiceItemMap> voiceAnnouncements = [];
  core.Set<core.String> hiddenItemIds = {};

  TvRemoteController() {
    final cfg = TvRemoteConfigService.getLocalConfig();
    shopPhoneCtrl = TextEditingController();
    slideSecondsCtrl = TextEditingController();
    countdownLabelCtrl = TextEditingController();
    adTitleCtrl = TextEditingController();
    adSubtitleCtrl = TextEditingController();
    _applyConfigToState(cfg);
    isLoading = false;
    _refreshFromCloud();
  }

  void _applyConfigToState(TvConfigMap cfg) {
    shopPhoneCtrl.text = cfg['shopPhone']?.toString() ?? '03012700351';
    slideSecondsCtrl.text =
        (cfg['slideDurationSeconds'] ?? 26).toString();
    countdownLabelCtrl.text =
        cfg['offerCountdownLabel']?.toString() ?? 'مفت گفٹ آفر ختم ہونے میں:';
    adTitleCtrl.text = cfg['fullscreenAdTitle']?.toString() ?? '';
    adSubtitleCtrl.text = cfg['fullscreenAdSubtitle']?.toString() ?? '';

    enableBudgetFinder = cfg['enableBudgetFinder'] != false;
    enableVoiceTts = cfg['enableVoiceTts'] == true;
    forceFullscreenAd = cfg['forceFullscreenAd'] == true;
    enableAutoAdBreak = cfg['enableAutoAdBreak'] != false;
    sortDescending = cfg['sortDescending'] == true;
    waitFullScroll = cfg['waitFullScroll'] != false;

    tickerAnnouncements = (cfg['tickerAnnouncements'] as core.List?)
            ?.map((e) => e.toString())
            .toList() ??
        [];
    trustDeals = (cfg['trustDeals'] as core.List?)
            ?.map((e) => e.toString())
            .toList() ??
        [];
    hiddenItemIds = (cfg['hiddenItemIds'] as core.List?)
            ?.map((e) => e.toString().trim())
            .toSet() ??
        {};

    final rawVoice = cfg['voiceAnnouncements'] as core.List?;
    voiceAnnouncements = rawVoice != null
        ? rawVoice.whereType<core.Map>().map((m) {
            return {
              'tag': (m['tag'] ?? 'اعلان').toString(),
              'title': (m['title'] ?? '').toString(),
              'script': (m['script'] ?? '').toString(),
            };
          }).toList()
        : [];
  }

  core.Future<void> _refreshFromCloud() async {
    final cloudCfg = await TvRemoteConfigService.fetchAndSyncFromCloud();
    _applyConfigToState(cloudCfg);
    notifyListeners();
  }

  void setTab(core.int idx) {
    selectedTabIndex = idx;
    statusMessage = null;
    notifyListeners();
  }

  void setEnableBudgetFinder(core.bool v) {
    enableBudgetFinder = v;
    notifyListeners();
  }

  void setEnableVoiceTts(core.bool v) {
    enableVoiceTts = v;
    notifyListeners();
  }

  void setSortDescending(core.bool v) { sortDescending = v; notifyListeners(); }
  void setWaitFullScroll(core.bool v) { waitFullScroll = v; notifyListeners(); }
  void setEnableAutoAdBreak(core.bool v) {
    enableAutoAdBreak = v;
    notifyListeners();
  }

  core.Future<void> toggleForceFullscreenAdNow(core.bool v) async {
    forceFullscreenAd = v;
    notifyListeners();
    final ok = await TvRemoteConfigService.saveAndPushConfig({
      'forceFullscreenAd': v,
      'fullscreenAdTitle': adTitleCtrl.text.trim(),
      'fullscreenAdSubtitle': adSubtitleCtrl.text.trim(),
    });
    isStatusError = !ok;
    statusMessage = ok
        ? (v
            ? '📺 فل اسکرین آفر اشتہار لائیو TV پر چلا دیا گیا!'
            : '✅ فل اسکرین اشتہار بند کر کے نارمل شو روم ڈسپلے بحال کر دیا گیا!')
        : '⚠️ انٹرنیٹ یا سرور رابطے میں مسئلہ پیش آیا۔';
    notifyListeners();
  }

  void addTickerItem(core.String text) {
    final clean = text.trim();
    if (clean.isNotEmpty) {
      tickerAnnouncements.add(clean);
      notifyListeners();
    }
  }

  void editTickerItem(core.int idx, core.String text) {
    final clean = text.trim();
    if (clean.isNotEmpty && idx >= 0 && idx < tickerAnnouncements.length) {
      tickerAnnouncements[idx] = clean;
      notifyListeners();
    }
  }

  void removeTickerItem(core.int idx) {
    if (idx >= 0 && idx < tickerAnnouncements.length) {
      tickerAnnouncements.removeAt(idx);
      notifyListeners();
    }
  }

  void addTrustDeal(core.String text) {
    final clean = text.trim();
    if (clean.isNotEmpty) {
      trustDeals.add(clean);
      notifyListeners();
    }
  }

  void editTrustDeal(core.int idx, core.String text) {
    final clean = text.trim();
    if (clean.isNotEmpty && idx >= 0 && idx < trustDeals.length) {
      trustDeals[idx] = clean;
      notifyListeners();
    }
  }

  void removeTrustDeal(core.int idx) {
    if (idx >= 0 && idx < trustDeals.length) {
      trustDeals.removeAt(idx);
      notifyListeners();
    }
  }

  void addVoiceAnnouncement(
      core.String tag, core.String title, core.String script) {
    if (script.trim().isEmpty) return;
    voiceAnnouncements.add({
      'tag': tag.trim().isEmpty ? 'لائیو اعلان' : tag.trim(),
      'title': title.trim().isEmpty ? 'نایاب قسط پوائنٹ آفر' : title.trim(),
      'script': script.trim(),
    });
    notifyListeners();
  }

  void editVoiceAnnouncement(
      core.int idx, core.String tag, core.String title, core.String script) {
    if (idx >= 0 &&
        idx < voiceAnnouncements.length &&
        script.trim().isNotEmpty) {
      voiceAnnouncements[idx] = {
        'tag': tag.trim().isEmpty ? 'لائیو اعلان' : tag.trim(),
        'title': title.trim(),
        'script': script.trim(),
      };
      notifyListeners();
    }
  }

  void removeVoiceAnnouncement(core.int idx) {
    if (idx >= 0 && idx < voiceAnnouncements.length) {
      voiceAnnouncements.removeAt(idx);
      notifyListeners();
    }
  }

  void toggleStockVisibilityOnTv(core.String stockId, core.bool showOnTv) {
    if (showOnTv) {
      hiddenItemIds.remove(stockId);
    } else {
      hiddenItemIds.add(stockId);
    }
    notifyListeners();
  }

  StockRecordList getActiveStockForTv() {
    final box = HiveBoxManager.getBox(BoxNames.stockBox);
    final StockRecordList items = [];
    for (final key in box.keys) {
      final raw = box.get(key);
      if (raw is core.Map && raw['isDeleted'] != true) {
        final item = StockRecordMap.from(raw);
        final st =
            (item['status']?.toString() ?? 'AVAILABLE').trim().toUpperCase();
        if (st == 'AVAILABLE' || st == 'ON_ORDER') {
          item['id'] = item['id']?.toString() ?? key.toString();
          items.add(item);
        }
      }
    }
    items.sort((a, b) =>
        (b['id']?.toString() ?? '').compareTo(a['id']?.toString() ?? ''));
    return items;
  }

  core.Future<void> saveAllTvSettings() async {
    isSaving = true;
    statusMessage = null;
    notifyListeners();

    final core.int sec =
        (core.int.tryParse(slideSecondsCtrl.text.trim()) ?? 26).clamp(8, 120);

    final ok = await TvRemoteConfigService.saveAndPushConfig({
      'shopPhone': shopPhoneCtrl.text.trim(),
      'slideDurationSeconds': sec,
      'enableBudgetFinder': enableBudgetFinder,
      'enableVoiceTts': enableVoiceTts,
      'forceFullscreenAd': forceFullscreenAd,
      'enableAutoAdBreak': enableAutoAdBreak,
      'sortDescending': sortDescending,
      'waitFullScroll': waitFullScroll,
      'fullscreenAdTitle': adTitleCtrl.text.trim(),
      'fullscreenAdSubtitle': adSubtitleCtrl.text.trim(),
      'offerCountdownLabel': countdownLabelCtrl.text.trim(),
      'tickerAnnouncements': tickerAnnouncements,
      'trustDeals': trustDeals,
      'voiceAnnouncements': voiceAnnouncements,
      'hiddenItemIds': hiddenItemIds.toList(),
    });

    isSaving = false;
    isStatusError = !ok;
    statusMessage = ok
        ? '✅ تمام TV شو روم سیٹنگز محفوظ ہو کر 42 انچ LED اسکرین پر لائیو ہو گئیں!'
        : '⚠️ محفوظ کرتے وقت مسئلہ پیش آیا، انٹرنیٹ چیک کر کے دوبارہ کوشش کریں۔';
    notifyListeners();
  }

  @core.override
  void dispose() {
    shopPhoneCtrl.dispose();
    slideSecondsCtrl.dispose();
    countdownLabelCtrl.dispose();
    adTitleCtrl.dispose();
    adSubtitleCtrl.dispose();
    super.dispose();
  }
}