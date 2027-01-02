import '../stamp_agreement/components/template_sync_status_badge.dart';
import 'dart:io';
import 'components/cnic_scanner_crop_dialog_ui.dart';
import 'services/cnic_mlkit_scanner_service.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/box_names.dart';
import '../../core/database/hive_box_manager.dart';
import '../agreement_bucket_view/bucket_view_page.dart';
import '../customer_directory/customer_directory_page.dart';
import '../pos_pending_orders/pos_pending_orders_page.dart';
import '../pos_pending_orders/services/pos_pending_orders_service.dart';
import '../pos_remote_control/pos_remote_page.dart';
import '../pos_remote_control/services/pos_remote_config_service.dart';
import '../stamp_agreement/stamp_studio_page.dart';
import '../stock_inventory/stock_inventory_page.dart';
import 'agreement_counter_controller.dart';
import 'cnic_studio_page.dart';
import 'components/counter_bundle_selector_ui.dart';
import 'components/counter_canvas_viewer_ui.dart';
import '../mobile_handover/mobile_handover_page.dart';
import 'components/counter_floating_dock_ui.dart';
import 'components/counter_menu_drawer_ui.dart';
import 'models/cnic_card_slot_model.dart';
import 'services/counter_media_picker_service.dart';
import 'services/counter_navigation_service.dart';
import 'services/counter_render_service.dart';
import 'services/counter_storage_handler_service.dart';

class AgreementCounterPage extends StatefulWidget {
  const AgreementCounterPage({super.key});
  @override
  State<AgreementCounterPage> createState() => _AgreementCounterPageState();
}

class _AgreementCounterPageState extends State<AgreementCounterPage> {
  late final AgreementCounterController _c;
  final List<GlobalKey> _canvasKeys = [];
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _c = AgreementCounterController();
    _c.addListener(() => mounted ? setState(() {}) : null);
    _c.init();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _syncKeys(int count) {
    if (_canvasKeys.length != count) {
      _canvasKeys
        ..clear()
        ..addAll(List.generate(count, (_) => GlobalKey()));
    }
  }

  Future<void> _handleDeleteTemplate(String title) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await CounterStorageHandlerService.deleteTemplate(title);
    if (!mounted) return;
    if (ok) {
      _c.loadTemplates();
      messenger.showSnackBar(
        SnackBar(content: Text('ٹیمپلیٹ "$title" کامیابی سے ڈیلیٹ ہو گیا')),
      );
    }
  }

  Future<void> _openCnicStudio() async {
    final res = await Navigator.push<CnicStudioResult>(
      context,
      MaterialPageRoute(
        builder: (_) => CnicStudioPage(
          initialHeader: _c.customCnicHeader ??
              'نایاب قسط پوائنٹ — تصدیق شدہ شناختی کارڈ ریکارڈ',
          initialFooter: _c.customCnicFooter ??
              'دستخط / انگوٹھا خریدار: ______________________        دستخط / انگوٹھا ضامن: ______________________',
          initialShowFooter: _c.customCnicShowFooter,
          initialCards:
              (_c.customCnicCards != null && _c.customCnicCards!.isNotEmpty)
                  ? _c.customCnicCards!
                  : [
                      CnicCardSlotModel(
                        id: 'cust',
                        title: '1. خریدار (کسٹمر) شناختی کارڈ',
                        name: _c.currentFieldValues['کسٹمر کا نام'] ?? '',
                        cnic: _c.currentFieldValues['شناختی کارڈ'] ?? '',
                        frontUrl: _c.currentFieldValues['_customerCnicFrontUrl'],
                        backUrl: _c.currentFieldValues['_customerCnicBackUrl'],
                      ),
                      CnicCardSlotModel(
                        id: 'guar',
                        title: '2. ضامن (Guarantor) شناختی کارڈ',
                        name: _c.currentFieldValues['ضامن کا نام'] ?? '',
                        cnic: _c.currentFieldValues['ضامن شناختی کارڈ'] ?? '',
                        frontUrl:
                            _c.currentFieldValues['_guarantorCnicFrontUrl'],
                        backUrl: _c.currentFieldValues['_guarantorCnicBackUrl'],
                      ),
                      CnicCardSlotModel(
                        id: 'w1',
                        title: '3. گواہ / اضافی شناختی کارڈ',
                      ),
                    ],
        ),
      ),
    );
    if (res != null && mounted) {
      _c.applyCustomCnicStudio(
        header: res.headerTitle,
        footer: res.footerText,
        showFooter: res.showFooter,
        cards: res.cards,
      );
    }
  }

  Future<void> _printLegalTray() async {
    final List<int> indexes = [];
    for (int i = 0; i < _c.bundlePages.length; i++) {
      if (_c.bundlePages[i].originalPaperSize.toLowerCase().contains('legal')) {
        indexes.add(i);
      }
    }
    await CounterRenderService.printSelectivePages(
      allKeys: _canvasKeys,
      pageIndexesToPrint: indexes,
      docTitle: 'ای-اسٹامپ قانونی دستاویزات',
      targetFormat: PdfPageFormat.legal,
    );
  }

  Future<void> _printA4Tray() async {
    final List<int> indexes = [];
    for (int i = 0; i < _c.bundlePages.length; i++) {
      if (!_c.bundlePages[i].originalPaperSize.toLowerCase().contains('legal')) {
        indexes.add(i);
      }
    }
    await CounterRenderService.printSelectivePages(
      allKeys: _canvasKeys,
      pageIndexesToPrint: indexes,
      docTitle: 'دفتری رسیدیں و واؤچرز',
      targetFormat: PdfPageFormat.a4,
    );
  }

  Future<void> _printAllPagesAsA4() async {
    final List<int> allIndexes = List.generate(_c.bundlePages.length, (i) => i);
    await CounterRenderService.sharePdfDirect(
      allKeys: _canvasKeys,
      pageIndexesToPrint: allIndexes,
      docTitle: 'مکمل قسط فائل (تمام صفحات A4)',
      targetFormat: PdfPageFormat.a4,
    );
  }

  void _openPrintAndSaveSheet() {
    final bool isCompleted = _c.activeDeal != null;
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'پرنٹ اور آرڈر مکمل کریں',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    color: AppColors.primaryEmerald,
                  ),
                ),
                const Divider(),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _c.legalPagesCount > 0
                            ? () {
                                Navigator.pop(ctx);
                                _printLegalTray();
                              }
                            : null,
                        icon: const Icon(Icons.print, size: 19),
                        label: Text('اسٹامپ (${_c.legalPagesCount} Legal)'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.brown.shade800,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _c.a4PagesCount > 0
                            ? () {
                                Navigator.pop(ctx);
                                _printA4Tray();
                              }
                            : null,
                        icon: const Icon(Icons.receipt_long, size: 19),
                        label: Text('رسیدیں (${_c.a4PagesCount} A4)'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryEmerald,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    _printAllPagesAsA4();
                  },
                  icon: const Icon(Icons.share_outlined,
                      color: AppColors.primaryEmerald),
                  label: const Text(
                    'تمام صفحات مشترکہ A4 پی ڈی ایف',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryEmerald,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    side: const BorderSide(color: AppColors.primaryEmerald),
                  ),
                ),
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    _openDeliveryModalManually();
                  },
                  icon: Icon(
                    isCompleted ? Icons.verified : Icons.camera_alt_outlined,
                  ),
                  label: Text(
                    isCompleted
                        ? 'موبائل حوالگی محفوظ ہے (دوبارہ دیکھیں)'
                        : 'موبائل حوالگی / سائن شدہ اسٹامپ محفوظ کریں',
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.goldHighlight,
                    foregroundColor: AppColors.textDark,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openDeliveryModalManually() async {
    final customerName = _c.currentFieldValues['کسٹمر کا نام'] ?? 'گاہک';
    final messenger = ScaffoldMessenger.of(context);
    final res = await Navigator.push<MobileHandoverResult>(
      context,
      MaterialPageRoute(
        builder: (_) => MobileHandoverPage(
          customerName: customerName,
          initialDeliveryPhotos: _c.tempDeliveryPhotoPaths,
          initialSignedDocPhotos: _c.tempSignedDocPhotoPaths,
          initialAudioPaths: _c.tempAudioPaths,
          initialVideoPaths: _c.tempVideoPaths,
        ),
      ),
    );
    if (res != null && mounted) {
      _c.tempDeliveryPhotoPaths = List<String>.from(res.deliveryPhotoPaths);
      _c.tempSignedDocPhotoPaths = List<String>.from(res.signedDocPhotoPaths);
      _c.tempAudioPaths = List<String>.from(res.audioPaths);
      _c.tempVideoPaths = List<String>.from(res.videoPaths);
      if (res.completeHandover) {
        try {
          await _c.finalizeAndCompleteHandover();
          if (!mounted) return;
          messenger.showSnackBar(
            const SnackBar(
              content: Text('✅ معاہدہ و حوالگی (تصاویر، آڈیو، ویڈیو) محفوظ ہو گئی اور کاؤنٹر خالی کر دیا گیا!'),
              backgroundColor: AppColors.successGreen,
            ),
          );
        } catch (e) {
          if (!mounted) return;
          messenger.showSnackBar(
            SnackBar(
              content: Text(e.toString().replaceAll('Exception: ', '')),
              backgroundColor: AppColors.errorRed,
            ),
          );
        }
      }
    }
  }


  Future<void> _pickAttachmentFromGalleryOrPdf({required bool isPdf}) async {
    try {
      if (isPdf) {
        final res = await FilePicker.platform.pickFiles(
          type: FileType.custom,
          allowedExtensions: ['pdf'],
          allowMultiple: true,
          withData: kIsWeb,
        );
        if (res == null || res.files.isEmpty) return;
        for (final f in res.files) {
          if (kIsWeb && f.bytes != null) {
            _c.addCustomerAttachment('data:application/pdf;base64,${base64Encode(f.bytes!)}');
          } else if (f.path != null && f.path!.isNotEmpty) {
            _c.addCustomerAttachment(f.path!);
          }
        }
      } else {
        final files = await ImagePicker().pickMultiImage(imageQuality: 85);
        for (final f in files) {
          if (kIsWeb) {
            final bytes = await f.readAsBytes();
            _c.addCustomerAttachment('data:image/jpeg;base64,${base64Encode(bytes)}');
          } else {
            _c.addCustomerAttachment(f.path);
          }
        }
      }
    } catch (_) {}
  }

  void _openAttachmentsSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (bCtx, setSheetState) => Directionality(
          textDirection: TextDirection.rtl,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'اضافی ثبوت و منسلک دستاویزات',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      color: AppColors.primaryEmerald,
                    ),
                  ),
                  const Divider(),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            if (CnicMlkitScannerService.isSupported) {
                              final scanned = await CnicMlkitScannerService.scanDocument(allowGalleryImport: true);
                              if (scanned != null && scanned.isNotEmpty) {
                                _c.addCustomerAttachment(scanned);
                                if (bCtx.mounted) setSheetState(() {});
                              }
                            } else {
                              final att = await CounterMediaPickerService.capturePhoto(prefixName: 'att');
                              if (att != null && mounted) {
                                final edited = await CnicScannerCropDialogUi.show(
                                  context,
                                  imagePathOrDataUrl: att,
                                  title: 'دستاویز سیدھی و ایڈجسٹ کریں',
                                );
                                _c.addCustomerAttachment(edited ?? att);
                                if (bCtx.mounted) setSheetState(() {});
                              }
                            }
                          },
                          icon: const Icon(Icons.camera_alt_outlined, size: 17),
                          label: const Text('کیمرہ'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryEmerald,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            await _pickAttachmentFromGalleryOrPdf(isPdf: false);
                            if (bCtx.mounted) setSheetState(() {});
                          },
                          icon: const Icon(Icons.photo_library_outlined, size: 17),
                          label: const Text('گیلری'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.teal.shade700,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            await _pickAttachmentFromGalleryOrPdf(isPdf: true);
                            if (bCtx.mounted) setSheetState(() {});
                          },
                          icon: const Icon(Icons.picture_as_pdf_rounded, size: 17),
                          label: const Text('PDF'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red.shade700,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (_c.customerAttachments.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 240),
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: _c.customerAttachments.length,
                        itemBuilder: (_, idx) {
                          final item = _c.customerAttachments[idx];
                          final isPdf = item.toLowerCase().endsWith('.pdf') ||
                              item.toLowerCase().startsWith('data:application/pdf');
                          return Container(
                            margin: const EdgeInsets.only(bottom: 6),
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: isPdf ? const Color(0xFFFEF2F2) : const Color(0xFFF0FDF4),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: isPdf ? Colors.red.shade300 : AppColors.primaryEmerald,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  isPdf ? Icons.picture_as_pdf_rounded : Icons.image_outlined,
                                  color: isPdf ? Colors.red : AppColors.primaryEmerald,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    isPdf ? 'ثبوت #${idx + 1} (PDF فائل)' : 'ثبوت #${idx + 1} (تصویر)',
                                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13.5),
                                  ),
                                ),
                                if (!isPdf)
                                  IconButton(
                                    icon: const Icon(Icons.crop_rotate_rounded, color: Colors.amber),
                                    tooltip: 'پری ویو، روٹیٹ و کراپ',
                                    onPressed: () async {
                                      final edited = await CnicScannerCropDialogUi.show(
                                        context,
                                        imagePathOrDataUrl: item,
                                        title: 'ثبوت #${idx + 1} پری ویو، روٹیٹ و کراپ',
                                      );
                                      if (edited != null && edited.isNotEmpty) {
                                        _c.customerAttachments[idx] = edited;
                                        _c.recalculateBundle();
                                        if (bCtx.mounted) setSheetState(() {});
                                      }
                                    },
                                  ),
                                IconButton(
                                  icon: const Icon(Icons.edit_note_rounded, color: AppColors.primaryEmerald),
                                  tooltip: 'اسٹامپ اسٹوڈیو میں کھولیں',
                                  onPressed: () {
                                    Navigator.pop(ctx);
                                    Uint8List? pdfBytes;
                                    Uint8List? imgBytes;
                                    try {
                                      if (isPdf) {
                                        if (item.startsWith('data:application/pdf')) {
                                          final comma = item.indexOf(',');
                                          if (comma != -1) pdfBytes = base64Decode(item.substring(comma + 1));
                                        } else if (!kIsWeb) {
                                          pdfBytes = File(item).readAsBytesSync();
                                        }
                                      } else {
                                        if (item.startsWith('data:image')) {
                                          final comma = item.indexOf(',');
                                          if (comma != -1) imgBytes = base64Decode(item.substring(comma + 1));
                                        } else if (!kIsWeb) {
                                          imgBytes = File(item).readAsBytesSync();
                                        }
                                      }
                                    } catch (_) {}
                                    CounterNavigationService.openStudio(
                                      context,
                                      StampStudioPage(
                                        initialTitle: 'ثبوت #${idx + 1}',
                                        isTemporaryMode: true,
                                        initialPdfBytes: pdfBytes,
                                        initialImageBytes: imgBytes,
                                        initialEdit: _c.temporaryAttachmentEdits[idx],
                                      ),
                                    ).then((res) { if (res is Map) { _c.temporaryAttachmentEdits[idx] = Map<String, dynamic>.from(res); _c.recalculateBundle(); } });
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(Icons.close_rounded, color: AppColors.errorRed),
                                  tooltip: 'حذف کریں',
                                  onPressed: () {
                                    _c.removeCustomerAttachmentAt(idx);
                                    if (bCtx.mounted) setSheetState(() {});
                                  },
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        _c.clearCustomerAttachments();
                        if (bCtx.mounted) setSheetState(() {});
                      },
                      icon: const Icon(Icons.delete_sweep_outlined, color: AppColors.errorRed),
                      label: const Text(
                        'تمام اضافی ثبوت صاف کریں',
                        style: TextStyle(color: AppColors.errorRed, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    _syncKeys(_c.bundlePages.length);
    final int filled = _c.requiredFields
        .where((f) => (_c.currentFieldValues[f] ?? '').isNotEmpty)
        .length;
    final Map<String, bool> hasStampsMap = {
      for (final t in _c.availableTemplates)
        t: _c.customTemplateStamps.containsKey(t),
    };
    final bool isCompleted = _c.activeDeal != null;
    final activeName = _c.currentFieldValues['کسٹمر کا نام']?.trim() ?? '';
    final activeCnic = _c.currentFieldValues['شناختی کارڈ']?.trim() ?? '';
    final hasActiveParty = _c.activePosOrderId != null ||
        activeName.isNotEmpty ||
        activeCnic.isNotEmpty;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        key: _scaffoldKey,
        drawerEnableOpenDragGesture: true,
        drawerEdgeDragWidth: 80,
        backgroundColor: AppColors.backgroundLight,
        drawer: ValueListenableBuilder(
          valueListenable: HiveBoxManager.listenToBox(BoxNames.posDevicesBox),
          builder: (context, _, _) {
            final pendingDevices = PosRemoteConfigService.getRegisteredDevices()
                .where((d) =>
                    (d['status']?.toString() ?? 'PENDING').toUpperCase() ==
                    'PENDING')
                .length;
            return CounterMenuDrawerUi(
              pendingDevicesCount: pendingDevices,
              attachmentCount: _c.customerAttachments.length,
              onOpenStockInventory: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const StockInventoryPage()),
              ),
              onOpenPosRemote: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PosRemotePage()),
              ),
              onOpenCustomerDirectory: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const CustomerDirectoryPage()),
                );
                if (!mounted) return;
                _c.loadDraft();
                setState(() {});
              },
              onOpenBucket: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const BucketViewPage()),
              ).then((_) => _c.loadDraft()),
              onOpenDeliveryModal: _openDeliveryModalManually,
              onClearAttachments: _c.clearCustomerAttachments,
            );
          },
        ),
        body: Stack(
          children: [
            Column(
          children: [
            // Edge-to-edge Emerald AppBar with status bar merged cleanly
            Container(
              color: AppColors.primaryEmerald,
              padding: EdgeInsets.fromLTRB(
                8,
                MediaQuery.of(context).padding.top + 6,
                8,
                8,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      ValueListenableBuilder(
                        valueListenable:
                            HiveBoxManager.listenToBox(BoxNames.posDevicesBox),
                        builder: (context, _, _) {
                          final pendingDevices =
                              PosRemoteConfigService.getRegisteredDevices()
                                  .where((d) =>
                                      (d['status']?.toString() ?? 'PENDING')
                                          .toUpperCase() ==
                                      'PENDING')
                                  .length;
                          return GestureDetector(behavior: HitTestBehavior.opaque, onTap: () => _scaffoldKey.currentState?.openDrawer(), child: Stack(clipBehavior: Clip.none, children: [IconButton(
                                icon: const Icon(Icons.menu_rounded,
                                    color: Colors.white, size: 26),
                                visualDensity: VisualDensity.compact,
                                onPressed: () =>
                                    _scaffoldKey.currentState?.openDrawer(),
                              ),
                              if (pendingDevices > 0)
                                Positioned(
                                  top: 4,
                                  left: 4,
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: const BoxDecoration(
                                      color: AppColors.errorRed,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Text(
                                      '$pendingDevices',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ));
                        },
                      ),
                      const Expanded(
                        child: Text(
                          'نایاب قسط پوائنٹ — ایگریمنٹ کاؤنٹر',
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      const TemplateSyncStatusBadge(),
                    ],
                  ),
                  if (hasActiveParty) ...[
                    const SizedBox(height: 4),
                    InkWell(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const BucketViewPage()),
                      ).then((_) => _c.loadDraft()),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.goldHighlight,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              activeName.isNotEmpty
                                  ? activeName
                                  : (activeCnic.isNotEmpty
                                      ? activeCnic
                                      : 'منتخب آرڈر'),
                              style: const TextStyle(
                                color: AppColors.textDark,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(width: 6),
                            GestureDetector(
                              onTap: _c.clearActiveCustomerBucket,
                              child: const Icon(
                                Icons.close_rounded,
                                size: 19,
                                color: AppColors.errorRed,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Slim Template Bundle Selector Strip (frozen Select All/Clear + scrollable chips + edit + +PDF)
            CounterBundleSelectorUi(
              availableTemplates: _c.availableTemplates,
              selectedTemplates: _c.selectedTemplates,
              templateModelsMap: _c.templateModelsMap,
              templateHasCustomStamp: hasStampsMap,
              onToggleTemplate: _c.toggleTemplateSelection,
              onSelectAll: _c.selectAllTemplates,
              onClearAll: _c.clearAllSelectedTemplates,
              onOpenSingleEditor: (t) async {
                if (t == 'شناختی کارڈ کاپی (CNIC A4)') {
                  await _openCnicStudio();
                  return;
                }
                CounterNavigationService.openEditor(context, t)
                    .then((_) => _c.init());
              },
              onDeleteTemplate: _handleDeleteTemplate,
              onAttachStampToTemplate: _c.attachStampToTemplate,
              onReorderIndex: _c.reorderTemplatesByIndex, filledFieldsCount: filled, totalFieldsCount: _c.requiredFields.length, onOpenBucket: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BucketViewPage())).then((_) => _c.loadDraft()),
            ),

            // MAXIMIZED DOCUMENT PREVIEW WITH FLOATING STATUS OVERLAY
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Stack(
                  children: [
                    CounterCanvasViewerUi(
                      pages: _c.bundlePages,
                      pageBoundaryKeys: _canvasKeys,
                      isLoading: _c.isRenderingStamp,
                      fontSize: _c.fontSize,
                      customCnicHeader: _c.customCnicHeader,
                      customCnicFooter: _c.customCnicFooter,
                      customCnicShowFooter: _c.customCnicShowFooter,
                      customCnicCards: _c.customCnicCards,
                    ),
                    Positioned(
                      bottom: 10,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: InkWell(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const BucketViewPage()),
                          ).then((_) => _c.loadDraft()),
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 8),
                            decoration: BoxDecoration(
                              color: (_c.requiredFields.isNotEmpty &&
                                      filled == _c.requiredFields.length)
                                  ? const Color(0xEE065F46)
                                  : const Color(0xEE1E293B),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: AppColors.goldHighlight,
                                width: 1.3,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black38,
                                  blurRadius: 6,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  (_c.requiredFields.isNotEmpty &&
                                          filled == _c.requiredFields.length)
                                      ? Icons.check_circle_rounded
                                      : Icons.error_outline_rounded,
                                  size: 19,
                                  color: (_c.requiredFields.isNotEmpty &&
                                          filled == _c.requiredFields.length)
                                      ? AppColors.goldHighlight
                                      : Colors.redAccent.shade100,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'صفحات: ${_c.bundlePages.length}  •  دستاویزات: ${_c.selectedTemplates.length + _c.customerAttachments.length}  •  فیلڈز: $filled/${_c.requiredFields.length}',
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
            Positioned(
              top: 0,
              bottom: 0,
              right: 0,
              width: 28,
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onHorizontalDragEnd: (details) {
                  if ((details.primaryVelocity ?? 0) < -120) {
                    _scaffoldKey.currentState?.openDrawer();
                  }
                },
                onHorizontalDragUpdate: (details) {
                  if (details.delta.dx < -6) {
                    _scaffoldKey.currentState?.openDrawer();
                  }
                },
              ),
            ),
          ],
        ),
        bottomNavigationBar: ValueListenableBuilder(
          valueListenable: HiveBoxManager.listenToBox(BoxNames.shopOrdersBox),
          builder: (context, _, _) {
            final pendingCount =
                PosPendingOrdersService.getPendingOrders().length;
            final unreadCash =
                PosPendingOrdersService.getUnreadCashSalesCount();
            return CounterFloatingDockUi(
              pendingOrdersCount: pendingCount,
              unreadCashCount: unreadCash,
              attachmentCount: _c.customerAttachments.length,
              isCompleted: isCompleted,
              onOpenPosOrders: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const PosPendingOrdersPage(),
                  ),
                ).then((_) {
                  _c.activeDeal = null;
                  _c.tempDeliveryPhotoPaths = [];
                  _c.tempSignedDocPhotoPaths = [];
                  _c.init();
                });
              },
              onOpenStampStudio: () => CounterNavigationService.openStudio(
                context,
                const StampStudioPage(),
              ).then((_) => _c.init()),
              onOpenCnicStudio: _openCnicStudio,
              onAddAttachment: _openAttachmentsSheet,
              onOpenPrintMenu: _openPrintAndSaveSheet,
            );
          },
        ),
      ),
    );
  }
}






