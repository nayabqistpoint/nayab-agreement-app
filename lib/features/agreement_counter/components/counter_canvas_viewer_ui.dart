import 'package:flutter/material.dart';
import '../../stamp_agreement/components/stamp_counter_preview.dart';
import '../services/counter_bundle_engine_service.dart';
import 'attachment_a4_sheet_ui.dart';
import 'cnic_copy_a4_sheet_ui.dart';
import '../models/cnic_card_slot_model.dart';

class CounterCanvasViewerUi extends StatelessWidget {
  final bool isLoading;
  final List<BundlePageMeta> pages;
  final List<GlobalKey> pageBoundaryKeys;
  final double fontSize;
  final String? customCnicHeader;
  final String? customCnicFooter;
  final bool customCnicShowFooter;
  final List<CnicCardSlotModel>? customCnicCards;

  const CounterCanvasViewerUi({
    super.key,
    required this.isLoading,
    required this.pages,
    required this.pageBoundaryKeys,
    required this.fontSize,
    this.customCnicHeader,
    this.customCnicFooter,
    this.customCnicShowFooter = true,
    this.customCnicCards,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade400,
        borderRadius: BorderRadius.circular(6),
      ),
      child: isLoading
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: Colors.teal),
                  SizedBox(height: 10),
                  Text(
                    'صفحات ہائی ڈیفینیشن رینڈر ہو رہے ہیں...',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ],
              ),
            )
          : InteractiveViewer(
              minScale: 0.8,
              maxScale: 3.5,
              boundaryMargin: const EdgeInsets.all(4),
              child: SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                child: Center(
                  child: Column(
                    children: List.generate(pages.length, (i) {
                      final page = pages[i];

                      return RepaintBoundary(
                        key: (i < pageBoundaryKeys.length)
                            ? pageBoundaryKeys[i]
                            : null,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 8.0),
                          child: page.text.startsWith('__ATTACHMENT_A4_SHEET__:') ? (() { final parts = page.text.substring('__ATTACHMENT_A4_SHEET__:'.length).split('|'); return AttachmentA4SheetUi(key: ValueKey('att_${i}_${(parts.isNotEmpty ? parts[0] : '').hashCode}'), imagePath: parts.isNotEmpty ? parts[0] : '', attachmentIndex: parts.length > 1 ? (int.tryParse(parts[1]) ?? 1) : 1, totalAttachments: parts.length > 2 ? (int.tryParse(parts[2]) ?? 1) : 1, fieldValues: page.fieldValues); })() : page.text == '__CNIC_A4_SHEET__' ? CnicCopyA4SheetUi(fieldValues: page.fieldValues, headerTitle: customCnicHeader, footerText: customCnicFooter, showFooter: customCnicShowFooter, customCards: customCnicCards) : StampCounterPreview(
                                  topMargin: page.topMargin,
                                  bottomMargin: page.bottomMargin,
                                  sideMargin: page.sideMargin,
                                  textContent: page.text,
                                  bgImage: page.stampBg,
                                  isFirstPage: page.isFirstPageOfDoc,
                                  fontSize: page.fontSize,
                                  paperSize: page.originalPaperSize,
                                  floatingBoxes: page.floatingBoxes,
                                  fieldValues: page.fieldValues,
                                  formattingSpans: page.formattingSpans,
                                ),
                        ),
                      );
                    }),
                  ),
                ),
              ),
            ),
    );
  }
}
