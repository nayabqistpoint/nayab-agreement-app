import 'package:flutter/foundation.dart';
import 'dart:io';
import 'dart:convert';
import '../../../../core/constants/box_names.dart';
import '../../../../core/database/hive_box_manager.dart';
import '../../../../core/models/document_template_model.dart';
import '../../../../core/models/overlay_box_model.dart';
import '../../../../core/utils/paper_pagination_helper.dart';
import '../../../../core/utils/tag_extraction_helper.dart';
import 'counter_render_service.dart';

class BundlePageMeta {
  final String templateTitle;
  final DocumentMode mode;
  final String text;
  final Uint8List? stampBg;
  final double topMargin;
  final double bottomMargin;
  final double sideMargin;
  final double fontSize;
  final bool isFirstPageOfDoc;
  final String originalPaperSize;
  final List<OverlayBoxModel> floatingBoxes;
  final Map<String, String> fieldValues;
  final List<Map<String, dynamic>> formattingSpans;

  BundlePageMeta({
    required this.templateTitle,
    required this.mode,
    required this.text,
    required this.stampBg,
    required this.topMargin,
    required this.bottomMargin,
    required this.sideMargin,
    required this.fontSize,
    required this.isFirstPageOfDoc,
    required this.originalPaperSize,
    required this.floatingBoxes,
    required this.fieldValues,
    this.formattingSpans = const [],
  });
}

class CounterBundleEngineService {
  static Future<({
    List<BundlePageMeta> bundlePages,
    List<String> combinedRequiredFields,
  })> processBundle({
    required List<String> selectedTitles,
    required Map<String, String> fieldValues,
    required double fontSize,
    required double fallbackTop,
    required double fallbackSubTop,
    required double fallbackBottom,
    required double fallbackSide,
    required String paperSize,
    Map<String, Uint8List>? customTemplateStamps,
    List<String> attachmentPaths = const [],
    Map<int, Map<String, dynamic>> temporaryAttachmentEdits = const {},
  }) async {
    if (selectedTitles.isEmpty) {
      return (
        bundlePages: [
          BundlePageMeta(
            templateTitle: '',
            mode: DocumentMode.stampOverlay,
            text: "ٹیمپلیٹ منتخب کریں",
            stampBg: null,
            topMargin: fallbackTop,
            bottomMargin: fallbackBottom,
            sideMargin: fallbackSide,
            fontSize: fontSize,
            isFirstPageOfDoc: true,
            originalPaperSize: 'A4',
            floatingBoxes: const [],
            fieldValues: fieldValues,
          )
        ],
        combinedRequiredFields: <String>[],
      );
    }

    final box = HiveBoxManager.getBox(BoxNames.templatesBox);
    final List<BundlePageMeta> allPages = [];
    final Set<String> fieldSet = {};

    for (final title in selectedTitles) {
      if (title == 'شناختی کارڈ کاپی (CNIC A4)') {
        allPages.add(BundlePageMeta(
          templateTitle: title,
          mode: DocumentMode.plainDocument,
          text: '__CNIC_A4_SHEET__',
          stampBg: null,
          topMargin: 0,
          bottomMargin: 0,
          sideMargin: 0,
          fontSize: fontSize,
          isFirstPageOfDoc: true,
          originalPaperSize: 'A4',
          floatingBoxes: const [],
          fieldValues: fieldValues,
        ));
        continue;
      }

      final raw = box.get(title);
      if (raw == null || raw is! Map) continue;
      final doc = DocumentTemplateModel.fromMap(Map<String, dynamic>.from(raw));
      if (doc.toMap()['isDeleted'] == true) continue;

      for (final f in doc.fields) {
        fieldSet.add(f.trim());
      }

      final String docPaperSize =
          doc.paperSize.isNotEmpty ? doc.paperSize : paperSize;
      final double docFontSize = (doc.fontSize > 6) ? doc.fontSize : fontSize;
      final double docP1Top = (doc.topMargin > 10) ? doc.topMargin : fallbackTop;
      final double docSubTop = (doc.subsequentTopMargin > 10)
          ? doc.subsequentTopMargin
          : fallbackSubTop;
      final double docBottom =
          (doc.bottomMargin > 10) ? doc.bottomMargin : fallbackBottom;
      final double docSubBottom = (doc.subsequentBottomMargin > 10)
          ? doc.subsequentBottomMargin
          : docBottom;
      final double docSide =
          (doc.sideMargin > 10) ? doc.sideMargin : fallbackSide;

      List<Uint8List?>? templateRasterizedPages;
      if (customTemplateStamps != null &&
          customTemplateStamps.containsKey(title)) {
        try {
          templateRasterizedPages = await CounterRenderService.renderPdfPages(
              customTemplateStamps[title]!);
        } catch (_) {}
      } else if (doc.base64Pdf != null && doc.base64Pdf!.isNotEmpty) {
        try {
          final decodedBytes = base64Decode(doc.base64Pdf!);
          templateRasterizedPages =
              await CounterRenderService.renderPdfPages(decodedBytes);
        } catch (_) {}
      }

      final replacedContent =
          TemplateService.replaceTags(doc.content, fieldValues);
      final docPages = AgreementPaginationService.paginate(
        fullText: replacedContent,
        fontSize: docFontSize,
        p1TopMargin: docP1Top,
        subsequentTopMargin: docSubTop,
        bottomMargin: docBottom,
        subsequentBottomMargin: docSubBottom,
        sideMargin: docSide,
        paperSize: docPaperSize,
      );

      for (int i = 0; i < docPages.length; i++) {
        final bool isFirst = i == 0;
        final double effectiveTop = isFirst ? docP1Top : docSubTop;
        final double effectiveBottom = isFirst ? docBottom : docSubBottom;
        Uint8List? bg;
        if (templateRasterizedPages != null &&
            templateRasterizedPages.isNotEmpty) {
          if (i < templateRasterizedPages.length) {
            bg = templateRasterizedPages[i];
          }
        }
        final pageFloating =
            doc.floatingBoxes.where((b) => b.pageIndex == i).toList();
        allPages.add(BundlePageMeta(
          templateTitle: title,
          mode: doc.mode,
          text: docPages[i],
          stampBg: bg,
          topMargin: effectiveTop,
          bottomMargin: effectiveBottom,
          sideMargin: docSide,
          fontSize: docFontSize,
          isFirstPageOfDoc: isFirst,
          originalPaperSize: docPaperSize,
          floatingBoxes: pageFloating,
          fieldValues: fieldValues,
          formattingSpans: isFirst ? doc.formattingSpans : const [],
        ));
      }
    }

    for (int a = 0; a < attachmentPaths.length; a++) {
      final path = attachmentPaths[a];
      final lower = path.toLowerCase();
      final isPdf = lower.endsWith('.pdf') || lower.startsWith('data:application/pdf');
      if (isPdf) {
        try {
          Uint8List? pdfBytes;
          if (path.startsWith('data:application/pdf')) {
            final idx = path.indexOf(',');
            if (idx != -1) pdfBytes = base64Decode(path.substring(idx + 1));
          } else if (!kIsWeb) {
            pdfBytes = await File(path).readAsBytes();
          }
          if (pdfBytes != null) {
            final rendered = await CounterRenderService.renderPdfPages(pdfBytes);
            if (rendered.isNotEmpty) {
              for (int p = 0; p < rendered.length; p++) {
                final edit = temporaryAttachmentEdits[a];
                final showBox = edit != null && edit['showRedBox'] == true;
                final editPaper = (edit != null && edit['paperSize'] != null) ? edit['paperSize'].toString() : 'A4';
                final editFont = (edit != null && edit['fontSize'] is num) ? (edit['fontSize'] as num).toDouble() : fontSize;
                final editTop = showBox ? (((p == 0 ? edit['topMargin'] : edit['subsequentTopMargin']) as num?)?.toDouble() ?? 35.0) : 0.0;
                final editBot = showBox ? (((p == 0 ? edit['bottomMargin'] : edit['subsequentBottomMargin']) as num?)?.toDouble() ?? 35.0) : 0.0;
                final editSide = showBox ? ((edit['sideMargin'] as num?)?.toDouble() ?? 25.0) : 0.0;
                final editBoxes = (edit != null && edit['overlayFields'] is List)
                    ? (edit['overlayFields'] as List).whereType().map((m) => OverlayBoxModel.fromMap(Map<String, dynamic>.from(m))).where((b) => b.pageIndex == p).toList()
                    : const <OverlayBoxModel>[];
                final editText = (showBox && p == 0) ? (edit['content']?.toString() ?? '') : '';
                allPages.add(BundlePageMeta(
                  templateTitle: (edit != null && edit['title'] != null) ? edit['title'].toString() : 'ثبوت #${a + 1} (صفحہ ${p + 1})',
                  mode: DocumentMode.plainDocument,
                  text: editText,
                  stampBg: rendered[p],
                  topMargin: editTop,
                  bottomMargin: editBot,
                  sideMargin: editSide,
                  fontSize: editFont,
                  isFirstPageOfDoc: p == 0,
                  originalPaperSize: editPaper,
                  floatingBoxes: editBoxes,
                  fieldValues: fieldValues,
                ));
              }
              continue;
            }
          }
        } catch (_) {}
      }
      final edit = temporaryAttachmentEdits[a];
      if (edit != null) {
        final showBox = edit['showRedBox'] == true;
        final editPaper = edit['paperSize']?.toString() ?? 'A4';
        final editFont = (edit['fontSize'] as num?)?.toDouble() ?? fontSize;
        final editTop = showBox ? ((edit['topMargin'] as num?)?.toDouble() ?? 35.0) : 0.0;
        final editBot = showBox ? ((edit['bottomMargin'] as num?)?.toDouble() ?? 35.0) : 0.0;
        final editSide = showBox ? ((edit['sideMargin'] as num?)?.toDouble() ?? 25.0) : 0.0;
        final editBoxes = (edit['overlayFields'] is List)
            ? (edit['overlayFields'] as List)
                .whereType()
                .map((m) => OverlayBoxModel.fromMap(Map<String, dynamic>.from(m)))
                .where((b) => b.pageIndex == 0)
                .toList()
            : const <OverlayBoxModel>[];
        final editText = showBox ? (edit['content']?.toString() ?? '') : '';
        Uint8List? imgBgBytes;
        try {
          if (path.startsWith('data:image')) {
            final idxComma = path.indexOf(',');
            if (idxComma != -1) imgBgBytes = base64Decode(path.substring(idxComma + 1));
          } else if (!kIsWeb) {
            imgBgBytes = await File(path).readAsBytes();
          }
        } catch (_) {}
        allPages.add(BundlePageMeta(
          templateTitle: edit['title']?.toString() ?? 'ثبوت #${a + 1}',
          mode: DocumentMode.plainDocument,
          text: editText,
          stampBg: imgBgBytes,
          topMargin: editTop,
          bottomMargin: editBot,
          sideMargin: editSide,
          fontSize: editFont,
          isFirstPageOfDoc: true,
          originalPaperSize: editPaper,
          floatingBoxes: editBoxes,
          fieldValues: fieldValues,
        ));
      } else {
        allPages.add(BundlePageMeta(
          templateTitle: 'ثبوت #${a + 1}',
          mode: DocumentMode.plainDocument,
          text: '__ATTACHMENT_A4_SHEET__:${attachmentPaths[a]}|${a + 1}|${attachmentPaths.length}',
          stampBg: null,
          topMargin: 0,
          bottomMargin: 0,
          sideMargin: 0,
          fontSize: fontSize,
          isFirstPageOfDoc: true,
          originalPaperSize: 'A4',
          floatingBoxes: const [],
          fieldValues: fieldValues,
        ));
      }
    }

    return (
      bundlePages: allPages.isEmpty
          ? [
              BundlePageMeta(
                templateTitle: '',
                mode: DocumentMode.stampOverlay,
                text: "ٹیمپلیٹ خالی ہے",
                stampBg: null,
                topMargin: fallbackTop,
                bottomMargin: fallbackBottom,
                sideMargin: fallbackSide,
                fontSize: fontSize,
                isFirstPageOfDoc: true,
                originalPaperSize: 'A4',
                floatingBoxes: const [],
                fieldValues: fieldValues,
              )
            ]
          : allPages,
      combinedRequiredFields: fieldSet.toList(),
    );
  }
}



