import 'models/stamp_span_style_model.dart';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'models/stamp_overlay_field_model.dart';
import 'services/stamp_box_style_service.dart';
import 'services/stamp_margin_service.dart';
import 'services/stamp_pdf_state_service.dart';
import 'services/stamp_rich_text_controller.dart';
import 'services/stamp_tag_service.dart';
import 'services/stamp_template_service.dart';

class StampStudioController extends ChangeNotifier {
  final TextEditingController titleController =
      TextEditingController(text: 'پنجاب ای-اسٹامپ معاہدہ');
  late final StampRichTextController bodyController;
  final StampPdfStateService pdfService = StampPdfStateService();
  final List<String> pinnedTags = List.from(StampTagService.defaultTags);
  TextSelection activeSelection = const TextSelection.collapsed(offset: 0);
  String paperSize = 'Legal';
  double topMargin = 320.0;
  double subsequentTopMargin = 65.0;
  double bottomMargin = 270.0;
  double subsequentBottomMargin = 65.0;
  double sideMargin = 40.0;
  double fontSize = 14.0;
  final List<StampOverlayFieldModel> overlayFields = [];
  String? selectedOverlayFieldId;
  String? pendingOverlayTag;
  bool isPendingOverlayStatic = false;
  bool showRedBox = true;

  bool get isOverlayPlacementActive =>
      pendingOverlayTag != null || isPendingOverlayStatic;

  double get currentToolbarScale => StampBoxStyleService.toolbarScale;

  StampStudioController() {
    bodyController = StampRichTextController(defaultFontSize: fontSize);
    bodyController.addListener(() {
      if (bodyController.selection.isValid) {
        activeSelection = bodyController.selection;
      }
    });
  }

  List<Uint8List?> get cachedStampPages => pdfService.cachedStampPages;
  String? get loadedPdfFileName => pdfService.loadedPdfFileName;

  TextSelection get effectiveSelection =>
      (bodyController.selection.isValid && bodyController.selection.start >= 0)
          ? bodyController.selection
          : (activeSelection.isValid && activeSelection.start >= 0)
              ? activeSelection
              : TextSelection.collapsed(offset: bodyController.text.length);

  double get currentActiveFontSize =>
      (effectiveSelection.isValid && !effectiveSelection.isCollapsed)
          ? bodyController.getSelectedFontSize(
              effectiveSelection.start,
              effectiveSelection.end,
            )
          : fontSize;

  Future<void> initTemporaryAttachment({
    required String title,
    Uint8List? pdfBytes,
    Uint8List? imageBytes,
    Map<String, dynamic>? initialEdit,
  }) async {
    titleController.text = (initialEdit != null && initialEdit['title'] != null)
        ? initialEdit['title'].toString()
        : title;
    bodyController.text = (initialEdit != null && initialEdit['content'] != null)
        ? initialEdit['content'].toString()
        : '';
    paperSize = (initialEdit != null && initialEdit['paperSize'] != null)
        ? initialEdit['paperSize'].toString()
        : 'A4';
    topMargin = (initialEdit != null && initialEdit['topMargin'] is num)
        ? (initialEdit['topMargin'] as num).toDouble()
        : 35.0;
    subsequentTopMargin = (initialEdit != null && initialEdit['subsequentTopMargin'] is num)
        ? (initialEdit['subsequentTopMargin'] as num).toDouble()
        : 35.0;
    bottomMargin = (initialEdit != null && initialEdit['bottomMargin'] is num)
        ? (initialEdit['bottomMargin'] as num).toDouble()
        : 35.0;
    subsequentBottomMargin = (initialEdit != null && initialEdit['subsequentBottomMargin'] is num)
        ? (initialEdit['subsequentBottomMargin'] as num).toDouble()
        : 35.0;
    sideMargin = (initialEdit != null && initialEdit['sideMargin'] is num)
        ? (initialEdit['sideMargin'] as num).toDouble()
        : 25.0;
    fontSize = (initialEdit != null && initialEdit['fontSize'] is num)
        ? (initialEdit['fontSize'] as num).toDouble()
        : 14.0;
    bodyController.defaultFontSize = fontSize;
    showRedBox = initialEdit != null && initialEdit['showRedBox'] == true;
    overlayFields.clear();
    if (initialEdit != null && initialEdit['overlayFields'] is List) {
      for (final raw in (initialEdit['overlayFields'] as List)) {
        if (raw is Map) {
          overlayFields.add(StampOverlayFieldModel.fromMap(raw));
        }
      }
      StampBoxStyleService.syncFromFields(overlayFields);
    }
    if (initialEdit != null && initialEdit['formattingSpans'] is List) {
      bodyController.formattingSpans = (initialEdit['formattingSpans'] as List)
          .whereType()
          .map((e) => StampSpanStyle.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }
    if (pdfBytes != null) {
      pdfService.setLoadedPdf(pdfBytes, title);
      await pdfService.renderPages(pdfBytes);
    } else if (imageBytes != null) {
      pdfService.loadedPdfFileName = title;
      pdfService.cachedStampPages = [imageBytes];
    }
    notifyListeners();
  }
  void initFromTemplate(String? title) async {
    if (title == null || title.isEmpty) return;
    final data = StampTemplateService.load(title);
    if (data == null) return;
    titleController.text = data.title;
    bodyController.text = data.content;
    paperSize = data.paperSize;
    topMargin = data.top;
    subsequentTopMargin = data.subTop;
    bottomMargin = data.bottom;
    subsequentBottomMargin = data.subBottom;
    sideMargin = data.side;
    fontSize = data.fontSize;
    bodyController.defaultFontSize = fontSize;
    overlayFields.clear();
    overlayFields.addAll(data.overlayFields);
    StampBoxStyleService.syncFromFields(overlayFields);
    bodyController.formattingSpans = data.formattingSpans.map((e) => StampSpanStyle.fromJson(e)).toList();
    if (data.pdfBytes != null) {
      pdfService.setLoadedPdf(data.pdfBytes!, data.fileName);
      await pdfService.renderPages(data.pdfBytes!);
    }
    notifyListeners();
  }

  void updateMargins({
    double? top,
    double? subTop,
    double? bottom,
    double? subBottom,
    double? side,
  }) {
    if (top != null) topMargin = StampMarginService.clampTop(top);
    if (subTop != null) subsequentTopMargin = StampMarginService.clampSubTop(subTop);
    if (bottom != null) bottomMargin = StampMarginService.clampBottom(bottom);
    if (subBottom != null) subsequentBottomMargin = StampMarginService.clampBottom(subBottom);
    if (side != null) sideMargin = StampMarginService.clampSide(side);
    notifyListeners();
  }

  void setPaperSize(String size) {
    paperSize = size;
    final m = StampMarginService.getDefaults(size);
    updateMargins(
      top: m.top,
      subTop: m.subTop,
      bottom: m.bottom,
      subBottom: 65.0,
      side: m.side,
    );
  }

  void updateFontSize(double size) {
    final target = StampMarginService.clampFontSize(size);
    final sel = effectiveSelection;
    if (sel.isValid && !sel.isCollapsed) {
      final current = bodyController.getSelectedFontSize(sel.start, sel.end);
      bodyController.incrementFontSizeInRange(sel.start, sel.end, target - current);
      activeSelection = bodyController.selection;
    } else {
      fontSize = target;
      bodyController.defaultFontSize = target;
    }
    notifyListeners();
  }

  void setPendingOverlay(String tag, {bool isStatic = false}) {
    if (pendingOverlayTag == tag && isPendingOverlayStatic == isStatic) {
      pendingOverlayTag = null;
      isPendingOverlayStatic = false;
    } else {
      pendingOverlayTag = tag;
      isPendingOverlayStatic = isStatic;
      selectedOverlayFieldId = null;
    }
    notifyListeners();
  }

  void cancelOverlayPlacement() {
    pendingOverlayTag = null;
    isPendingOverlayStatic = false;
    notifyListeners();
  }

  void toggleOverlayPlacementMode() {
    if (isOverlayPlacementActive) {
      cancelOverlayPlacement();
    } else {
      setPendingOverlay('', isStatic: true);
    }
  }

  void addOverlayFieldAtPosition(
    double x,
    double y, {
    int pageIndex = 0,
  }) {
    final String formattedTag;
    if (isPendingOverlayStatic) {
      formattedTag = '';
    } else if (pendingOverlayTag == '__empty_tag__' ||
        (pendingOverlayTag ?? '').trim().isEmpty) {
      formattedTag = '{{   }}';
    } else {
      final clean =
          pendingOverlayTag!.replaceAll('{{', '').replaceAll('}}', '').trim();
      formattedTag = '{{$clean}}';
    }

    final newField = StampBoxStyleService.createField(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      tag: formattedTag,
      x: x.clamp(10.0, 500.0),
      y: y.clamp(10.0, 950.0),
      pageIndex: pageIndex,
      isStaticText: isPendingOverlayStatic,
    );
    overlayFields.add(newField);
    selectedOverlayFieldId = newField.id;
    pendingOverlayTag = null;
    isPendingOverlayStatic = false;
    notifyListeners();
  }

  void selectOverlayField(String? id) {
    selectedOverlayFieldId = id;
    notifyListeners();
  }

  void updateOverlayFieldPosition(String id, double dx, double dy) {
    final idx = overlayFields.indexWhere((f) => f.id == id);
    if (idx != -1) {
      overlayFields[idx].x += dx;
      overlayFields[idx].y += dy;
      notifyListeners();
    }
  }

  void updateOverlayFieldHeight(String id, double newHeight) {
    final idx = overlayFields.indexWhere((f) => f.id == id);
    if (idx != -1) {
      overlayFields[idx].height = newHeight.clamp(28.0, 420.0);
      notifyListeners();
    }
  }
  void updateOverlayFieldWidth(String id, double newWidth) {
    final idx = overlayFields.indexWhere((f) => f.id == id);
    if (idx != -1) {
      overlayFields[idx].width = newWidth.clamp(60.0, 520.0);
      notifyListeners();
    }
  }

  void updateOverlayFieldFontSize(String id, double newSize) {
    final idx = overlayFields.indexWhere((f) => f.id == id);
    if (idx != -1) {
      final clamped = newSize.clamp(9.0, 36.0);
      overlayFields[idx].fontSize = clamped;
      StampBoxStyleService.rememberStyle(fontSize: clamped);
      notifyListeners();
    }
  }

  void toggleOverlayBold(String id) {
    final idx = overlayFields.indexWhere((f) => f.id == id);
    if (idx != -1) {
      final newState = !overlayFields[idx].isBold;
      overlayFields[idx].isBold = newState;
      StampBoxStyleService.rememberStyle(isBold: newState);
      notifyListeners();
    }
  }

  void toggleOverlayUnderline(String id) {
    final idx = overlayFields.indexWhere((f) => f.id == id);
    if (idx != -1) {
      final newState = !overlayFields[idx].isUnderline;
      overlayFields[idx].isUnderline = newState;
      StampBoxStyleService.rememberStyle(isUnderline: newState);
      notifyListeners();
    }
  }

  void updateOverlayFieldText(String id, String newText) {
    final idx = overlayFields.indexWhere((f) => f.id == id);
    if (idx != -1) {
      overlayFields[idx].tag = newText;
      final trimmed = newText.trim();
      if (trimmed.startsWith('{{') && trimmed.endsWith('}}')) {
        overlayFields[idx].isStaticText = false;
      }
      notifyListeners();
    }
  }

  void removeOverlayField(String id) {
    overlayFields.removeWhere((f) => f.id == id);
    if (selectedOverlayFieldId == id) selectedOverlayFieldId = null;
    notifyListeners();
  }

  void adjustToolbarScale(double delta) {
    final newScale = (StampBoxStyleService.toolbarScale + delta).clamp(1.0, 2.4);
    StampBoxStyleService.rememberStyle(newToolbarScale: newScale);
    notifyListeners();
  }

  void toggleRedBox() { showRedBox = !showRedBox; notifyListeners(); }
  void notify() => notifyListeners();

  List<String> paginateText() => StampTemplateService.paginate(
        text: bodyController.text,
        fontSize: fontSize,
        top: topMargin,
        subTop: subsequentTopMargin,
        bottom: bottomMargin,
        subBottom: subsequentBottomMargin,
        side: sideMargin,
        paperSize: paperSize,
      );

  Future<bool> saveTemplate() async => await StampTemplateService.save(
        title: titleController.text,
        content: bodyController.text,
        paperSize: paperSize,
        top: topMargin,
        subTop: subsequentTopMargin,
        bottom: bottomMargin,
        subBottom: subsequentBottomMargin,
        side: sideMargin,
        fontSize: fontSize,
        pdfBytes: pdfService.stampPdfBytes,
        fileName: pdfService.loadedPdfFileName,
        pages: paginateText(),
        overlayFields: overlayFields,
        formattingSpans: bodyController.formattingSpans.map((s) => s.toJson()).toList(),
      );

  @override
  void dispose() {
    titleController.dispose();
    bodyController.dispose();
    super.dispose();
  }
}

