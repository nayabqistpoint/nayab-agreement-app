import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../../core/constants/box_names.dart';
import '../../core/database/hive_box_manager.dart';
import '../../core/models/customer_deal_model.dart';
import '../../core/models/document_template_model.dart';
import '../../core/utils/smart_payload_parser.dart';
import 'services/counter_bundle_engine_service.dart';
import 'services/counter_deal_recorder_service.dart';
import 'services/counter_payload_builder.dart';
import 'services/counter_pos_order_service.dart';
import 'services/counter_render_service.dart';
import 'services/counter_storage_handler_service.dart';
import 'models/cnic_card_slot_model.dart';

class AgreementCounterController extends ChangeNotifier {
  List<String> selectedTemplates = [];
  String paperSize = 'Legal';
  double fontSize = 13.5;
  double topMargin = 320.0;
  double subsequentTopMargin = 65.0;
  double bottomMargin = 270.0;
  double sideMargin = 40.0;
  Map<String, Uint8List> customTemplateStamps = {};
  Map<String, String> currentFieldValues = {};
  List<String> availableTemplates = [];
  bool _templatesListenerAttached = false;
  Map<String, DocumentTemplateModel> templateModelsMap = {};
  List<BundlePageMeta> bundlePages = [];
  List<String> requiredFields = [];
  bool isRenderingStamp = false;
  CustomerDealModel? activeDeal;
  String? activePosOrderId;

  List<String> tempDeliveryPhotoPaths = [];
  List<String> tempSignedDocPhotoPaths = [];


  List<String> tempAudioPaths = [];
  List<String> tempVideoPaths = [];
  List<String> customerAttachments = [];

  Map<int, Map<String, dynamic>> temporaryAttachmentEdits = {};
  String? customCnicHeader;
  String? customCnicFooter;
  bool customCnicShowFooter = true;
  List<CnicCardSlotModel>? customCnicCards;

  void applyCustomCnicStudio({
    required String header,
    required String footer,
    required bool showFooter,
    required List<CnicCardSlotModel> cards,
  }) {
    customCnicHeader = header;
    customCnicFooter = footer;
    customCnicShowFooter = showFooter;
    customCnicCards = cards;
    persistState();
    notifyListeners();
  }

  int get legalPagesCount => bundlePages
      .where((p) => p.originalPaperSize.toLowerCase().contains('legal'))
      .length;
  int get a4PagesCount => bundlePages
      .where((p) => !p.originalPaperSize.toLowerCase().contains('legal'))
      .length;

  void init() {
    if (!_templatesListenerAttached) {
      _templatesListenerAttached = true;
      HiveBoxManager.listenToBox(BoxNames.templatesBox).addListener(() {
        loadTemplates();
        notifyListeners();
      });
    }
    loadDraft();
    loadTemplates();
  }

  void loadTemplates() {
    final all = CounterStorageHandlerService.getAllTemplates();
    final rawList = [...all.keys, 'شناختی کارڈ کاپی (CNIC A4)'];
    final box = HiveBoxManager.getBox(BoxNames.appConfigBox);
    final savedOrder = (box.get('counter_template_order') as List?)
            ?.map((e) => e.toString())
            .toList() ??
        [];
    if (savedOrder.isNotEmpty) {
      final ordered = <String>[];
      for (final name in savedOrder) {
        if (rawList.contains(name)) ordered.add(name);
      }
      for (final name in rawList) {
        if (!ordered.contains(name)) ordered.add(name);
      }
      availableTemplates = ordered;
      if (availableTemplates.isNotEmpty && selectedTemplates.isEmpty) { selectedTemplates = [availableTemplates.first]; }
    } else {
      availableTemplates = rawList;
    }
    templateModelsMap.clear();
    for (var entry in all.entries) {
      templateModelsMap[entry.key] = DocumentTemplateModel.fromMap(entry.value);
    }
    if (availableTemplates.isNotEmpty &&
        (selectedTemplates.isEmpty ||
            (selectedTemplates.length == 1 &&
                selectedTemplates.first == 'شناختی کارڈ کاپی (CNIC A4)' &&
                availableTemplates.first != 'شناختی کارڈ کاپی (CNIC A4)'))) {
      selectedTemplates = [availableTemplates.first];
    }
    recalculateBundle();
    notifyListeners();
  }

  void loadDraft() {
    final draft = CounterStorageHandlerService.getDraft();
    if (draft.containsKey('fieldValues') && draft['fieldValues'] is Map) {
      currentFieldValues = Map<String, String>.from(draft['fieldValues']);
    }
    if (draft.containsKey('selected_templates_bundle') &&
        draft['selected_templates_bundle'] is List) {
      final savedBundle = List<String>.from(draft['selected_templates_bundle']);
      if (savedBundle.isNotEmpty) {
        selectedTemplates = savedBundle;
      }
    }
    if (draft.containsKey('customerAttachments') && draft['customerAttachments'] is List) {
      customerAttachments = List<String>.from(draft['customerAttachments']);
    }
    if (draft.containsKey('temporaryAttachmentEdits') && draft['temporaryAttachmentEdits'] is Map) {
      temporaryAttachmentEdits.clear();
      (draft['temporaryAttachmentEdits'] as Map).forEach((k, v) {
        final idxKey = int.tryParse(k.toString());
        if (idxKey != null && v is Map) {
          temporaryAttachmentEdits[idxKey] = Map<String, dynamic>.from(v);
        }
      });
    }
    if (draft.containsKey('activePosOrderId')) {
      activePosOrderId = draft['activePosOrderId']?.toString();
    }
    recalculateBundle();
    notifyListeners();
  }

  void toggleTemplateSelection(String title) {
    if (selectedTemplates.contains(title)) {
      if (selectedTemplates.length > 1) {
        selectedTemplates.remove(title);
      }
    } else {
      selectedTemplates.add(title);
    }
    recalculateBundle();
    persistState();
    notifyListeners();
  }

  void selectAllTemplates() {
    selectedTemplates = List.from(availableTemplates);
    recalculateBundle();
    persistState();
    notifyListeners();
  }

  
  void reorderTemplates(String draggedTitle, String targetTitle) {
    final oldIndex = availableTemplates.indexOf(draggedTitle);
    final newIndex = availableTemplates.indexOf(targetTitle);
    if (oldIndex == -1 || newIndex == -1 || oldIndex == newIndex) return;
    availableTemplates.removeAt(oldIndex);
    availableTemplates.insert(newIndex, draggedTitle);
    final box = HiveBoxManager.getBox(BoxNames.appConfigBox);
    box.put('counter_template_order', availableTemplates);
    notifyListeners();
  }
  
  void reorderTemplatesByIndex(int oldIndex, int newIndex) {
    if (oldIndex < 0 || oldIndex >= availableTemplates.length) return;
    if (newIndex < 0) newIndex = 0;
    if (newIndex >= availableTemplates.length) {
      newIndex = availableTemplates.length - 1;
    }
    if (oldIndex == newIndex) return;
    final item = availableTemplates.removeAt(oldIndex);
    availableTemplates.insert(newIndex, item);
    HiveBoxManager.getBox(BoxNames.appConfigBox)
        .put('counter_template_order', List<String>.from(availableTemplates));
    selectedTemplates = [availableTemplates.first];
    persistState();
    recalculateBundle();
    notifyListeners();
  }
  void clearAllSelectedTemplates() {
    if (availableTemplates.isNotEmpty) {
      selectedTemplates = [availableTemplates.first];
    }
    recalculateBundle();
    persistState();
    notifyListeners();
  }

  Future<void> attachStampToTemplate(String templateTitle) async {
    final file = await CounterRenderService.pickStampFile();
    if (file != null && file.bytes != null) {
      customTemplateStamps[templateTitle] = file.bytes!;
      await recalculateBundle();
      notifyListeners();
    }
  }

  Future<void> recalculateBundle() async {
    isRenderingStamp = true;
    notifyListeners();
    final result = await CounterBundleEngineService.processBundle(
      selectedTitles: selectedTemplates,
      fieldValues: currentFieldValues,
      fontSize: fontSize,
      fallbackTop: topMargin,
      fallbackSubTop: subsequentTopMargin,
      fallbackBottom: bottomMargin,
      fallbackSide: sideMargin,
      paperSize: paperSize,
      customTemplateStamps: customTemplateStamps,
      attachmentPaths: customerAttachments,
      temporaryAttachmentEdits: temporaryAttachmentEdits,
    );
    bundlePages = result.bundlePages;
    requiredFields = result.combinedRequiredFields;
    for (var field in requiredFields) {
      if (!currentFieldValues.containsKey(field)) {
        currentFieldValues[field] = '';
      }
    }
    isRenderingStamp = false;
    persistState();
    notifyListeners();
  }

  void applyPosOrder(Map<String, dynamic> order) {
    final mappedFields = CounterPosOrderService.mapOrderToBucketFields(order);
    if (mappedFields.isNotEmpty) {
      currentFieldValues.clear();
      activePosOrderId = order['id']?.toString();
      activeDeal = null;
      tempDeliveryPhotoPaths = [];
      tempSignedDocPhotoPaths = [];
      tempAudioPaths = [];
      tempVideoPaths = [];
      customerAttachments = [];
      temporaryAttachmentEdits.clear();
      customCnicCards = null;
      customCnicHeader = null;
      customCnicFooter = null;
      customCnicShowFooter = true;
      if (availableTemplates.isNotEmpty) {
        selectedTemplates = [availableTemplates.first];
      }
      currentFieldValues.addAll(mappedFields);
      recalculateBundle();
      persistState();
      notifyListeners();
    }
  }

  void clearActiveCustomerBucket() {
    activePosOrderId = null;
    activeDeal = null;
    tempDeliveryPhotoPaths = [];
    tempSignedDocPhotoPaths = [];
    tempAudioPaths = [];
    tempVideoPaths = [];
    customerAttachments = [];
    temporaryAttachmentEdits.clear();
    customCnicCards = null;
    customCnicHeader = null;
    customCnicFooter = null;
    customCnicShowFooter = true;
    currentFieldValues.clear();
    recalculateBundle();
    persistState();
    notifyListeners();
  }

  Future<void> dismissPendingOrder(String orderId) async {
    await CounterPosOrderService.dismissOrderFromPending(orderId);
    if (activePosOrderId == orderId) {
      clearActiveCustomerBucket();
      return;
    }
    notifyListeners();
  }

  void applyScannedData(String rawScan) {
    final parsedMap = SmartPayloadParser.parseScannedInput(rawScan);
    if (parsedMap.isNotEmpty) {
      currentFieldValues.addAll(parsedMap);
      if (parsedMap.containsKey('شناختی کارڈ')) {
        final cnic = parsedMap['شناختی کارڈ']!;
        final box = HiveBoxManager.getBox(BoxNames.customersBox);
        final rawCust = box.get(cnic);
        if (rawCust is Map) {
          if (!currentFieldValues.containsKey('کسٹمر کا نام') ||
              currentFieldValues['کسٹمر کا نام']!.isEmpty) {
            currentFieldValues['کسٹمر کا نام'] =
                rawCust['fullName']?.toString() ?? '';
          }
          if (!currentFieldValues.containsKey('ولدیت') ||
              currentFieldValues['ولدیت']!.isEmpty) {
            currentFieldValues['ولدیت'] =
                rawCust['fatherName']?.toString() ?? '';
          }
          if (!currentFieldValues.containsKey('رابطہ نمبر') ||
              currentFieldValues['رابطہ نمبر']!.isEmpty) {
            currentFieldValues['رابطہ نمبر'] =
                rawCust['phone']?.toString() ?? '';
          }
          if (!currentFieldValues.containsKey('مستقل پتہ') ||
              currentFieldValues['مستقل پتہ']!.isEmpty) {
            currentFieldValues['مستقل پتہ'] =
                rawCust['address']?.toString() ?? '';
          }
        }
      }
      recalculateBundle();
      persistState();
      notifyListeners();
    }
  }

  Future<void> updateDeliveryPhotos(List<String> paths) async {
    tempDeliveryPhotoPaths = List<String>.from(paths);
    if (activeDeal != null) {
      await CounterDealRecorderService.updateDealMedia(
        dealId: activeDeal!.id,
        deliveryPhotoPaths: tempDeliveryPhotoPaths,
      );
      activeDeal = activeDeal!.copyWith(
        deliveryPhotoPaths: tempDeliveryPhotoPaths,
      );
    }
    notifyListeners();
  }

  Future<void> updateSignedDocPhotos(List<String> paths) async {
    tempSignedDocPhotoPaths = List<String>.from(paths);
    if (activeDeal != null) {
      await CounterDealRecorderService.updateDealMedia(
        dealId: activeDeal!.id,
        signedDocPhotoPaths: tempSignedDocPhotoPaths,
      );
      activeDeal = activeDeal!.copyWith(
        signedDocPhotoPaths: tempSignedDocPhotoPaths,
      );
    }
    notifyListeners();
  }

  Future<CustomerDealModel> finalizeAndCompleteHandover() async {
    final finalDelivery = tempDeliveryPhotoPaths.isNotEmpty
        ? tempDeliveryPhotoPaths
        : (activeDeal?.deliveryPhotoPaths ?? []);
    final finalSigned = tempSignedDocPhotoPaths.isNotEmpty
        ? tempSignedDocPhotoPaths
        : (activeDeal?.signedDocPhotoPaths ?? []);

    final deal = await CounterDealRecorderService.recordDeal(
      bundledTemplates: selectedTemplates,
      fieldValues: currentFieldValues,
      deliveryPhotoPaths: finalDelivery,
      signedDocPhotoPaths: finalSigned,
      audioPaths: List<String>.from(tempAudioPaths),
      videoPaths: List<String>.from(tempVideoPaths),
      attachmentPaths: List<String>.from(customerAttachments),
      attachmentEdits: temporaryAttachmentEdits.map((k, v) => MapEntry(k.toString(), Map<String, dynamic>.from(v))),
      activePosOrderId: activePosOrderId,
    );
    if (activePosOrderId != null && activePosOrderId!.isNotEmpty) {
      await CounterPosOrderService.markOrderAgreementCompleted(activePosOrderId!);
      activePosOrderId = null;
    }
    activeDeal = null;
    customCnicCards = null;
    customCnicHeader = null;
    customCnicFooter = null;
    customCnicShowFooter = true;
    currentFieldValues.clear();
    customerAttachments.clear();
    temporaryAttachmentEdits.clear();
    tempDeliveryPhotoPaths = [];
    tempSignedDocPhotoPaths = [];
    tempAudioPaths = [];
    tempVideoPaths = [];
    if (availableTemplates.isNotEmpty) {
      selectedTemplates = [availableTemplates.first];
    }
    recalculateBundle();
    persistState();
    notifyListeners();
    return deal;
  }

  void addCustomerAttachment(String path) { if (path.trim().isEmpty) return; customerAttachments.add(path.trim()); recalculateBundle(); notifyListeners(); }
  void removeCustomerAttachmentAt(int index) { if (index < 0 || index >= customerAttachments.length) return; customerAttachments.removeAt(index); temporaryAttachmentEdits.remove(index); recalculateBundle(); notifyListeners(); }
  void clearCustomerAttachments() { customerAttachments.clear(); temporaryAttachmentEdits.clear(); recalculateBundle(); notifyListeners(); }
  void persistState() {
    final payload = CounterPayloadBuilder.buildDraftPayload(
      templateTitle: selectedTemplates.isNotEmpty ? selectedTemplates.first : '',
      paperSize: paperSize,
      fontSize: fontSize,
      fieldValues: currentFieldValues,
    );
    payload['selected_templates_bundle'] = selectedTemplates;
    payload['activePosOrderId'] = activePosOrderId;
    payload['customerAttachments'] = List<String>.from(customerAttachments);
    payload['temporaryAttachmentEdits'] = temporaryAttachmentEdits.map((k, v) => MapEntry(k.toString(), v));
    CounterStorageHandlerService.saveDraftBatch(payload);
  }
}





