import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../../../../core/models/overlay_box_model.dart';
import '../../../../core/utils/tag_extraction_helper.dart';
import '../models/stamp_span_style_model.dart';
import '../services/stamp_span_parser_service.dart';

class StampCounterPreview extends StatelessWidget {
  final double topMargin;
  final double bottomMargin;
  final double sideMargin;
  final String textContent;
  final Uint8List? bgImage;
  final bool isFirstPage;
  final double fontSize;
  final String paperSize;
  final List<OverlayBoxModel> floatingBoxes;
  final Map<String, String> fieldValues;
  final List<Map<String, dynamic>> formattingSpans;

  const StampCounterPreview({
    super.key,
    required this.topMargin,
    required this.bottomMargin,
    required this.sideMargin,
    required this.textContent,
    required this.bgImage,
    required this.isFirstPage,
    required this.fontSize,
    this.paperSize = 'Legal',
    this.floatingBoxes = const [],
    this.fieldValues = const {},
    this.formattingSpans = const [],
  });

  String _resolveFloatingText(String rawText) {
    if (rawText.trim().isEmpty) return '';
    return TemplateService.replaceTags(rawText, fieldValues);
  }

  Widget _buildAlignedRichContent(
    String content,
    TextStyle baseStyle,
    List<StampSpanStyle> parsedSpans,
  ) {
    final lines = content.split('\n');
    final widgets = <Widget>[];

    for (final line in lines) {
      TextAlign align = TextAlign.right;
      String displayLine = line;

      if (line.startsWith('[C]')) {
        align = TextAlign.center;
        displayLine = line.replaceFirst(RegExp(r'^\[C\]\s*'), '');
      } else if (line.startsWith('[L]')) {
        align = TextAlign.left;
        displayLine = line.replaceFirst(RegExp(r'^\[L\]\s*'), '');
      } else if (line.startsWith('[R]')) {
        align = TextAlign.right;
        displayLine = line.replaceFirst(RegExp(r'^\[R\]\s*'), '');
      }

      widgets.add(
        SizedBox(
          width: double.infinity,
          child: Text.rich(
            StampSpanParserService.buildFormattedTextSpan(
              rawText: displayLine,
              baseStyle: baseStyle,
              formattingSpans: parsedSpans,
            ),
            textAlign: align,
            textDirection: TextDirection.rtl,
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: widgets,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isA4 = paperSize.toUpperCase() == 'A4';
    final double sheetWidth = isA4 ? 595.0 : 612.0;
    final double sheetHeight = isA4 ? 842.0 : 1008.0;
    final double boxW = (sheetWidth - (sideMargin * 2)).clamp(50.0, sheetWidth);
    final double boxH =
        (sheetHeight - topMargin - bottomMargin).clamp(40.0, sheetHeight);

    final baseStyle = TextStyle(
      fontFamily: 'JameelNoori',
      fontSize: fontSize,
      height: 1.85,
      fontWeight: FontWeight.w600,
      color: const Color(0xFF111111),
    );

    final parsedSpans = formattingSpans
        .map((e) => StampSpanStyle.fromJson(e))
        .toList();

    return FittedBox(
      fit: BoxFit.contain,
      child: Container(
        width: sheetWidth,
        height: sheetHeight,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(4),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 12,
              spreadRadius: 2,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            if (bgImage != null)
              Positioned.fill(
                child: Image.memory(
                  bgImage!,
                  fit: BoxFit.fill,
                  filterQuality: FilterQuality.high,
                ),
              )
            else
              Center(
                child: Opacity(
                  opacity: 0.05,
                  child: Text(
                    isFirstPage ? "سرکاری ای-اسٹامپ پیپر" : "اضافی سادہ ورق",
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            Positioned(
              top: topMargin,
              left: sideMargin,
              width: boxW,
              height: boxH,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12.0,
                  vertical: 8.0,
                ),
                child: ClipRect(
                  child: _buildAlignedRichContent(
                    textContent,
                    baseStyle,
                    parsedSpans,
                  ),
                ),
              ),
            ),
            ...floatingBoxes.map((box) {
              final resolvedText = _resolveFloatingText(box.tag);
              final double boxMaxW = (box.width > 30 ? box.width : 180.0)
                  .clamp(40.0, (sheetWidth - box.x - 8.0).clamp(40.0, sheetWidth));
              final double boxMinH = box.height > 20 ? box.height : 32.0;

              return Positioned(
                left: box.x,
                top: box.y,
                width: boxMaxW,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: 20,
                    minHeight: boxMinH,
                    maxWidth: boxMaxW,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 2,
                    ),
                    child: Text(
                      resolvedText,
                      textAlign: TextAlign.right,
                      textDirection: TextDirection.rtl,
                      softWrap: true,
                      style: TextStyle(
                        fontFamily: 'JameelNoori',
                        fontSize: box.fontSize,
                        height: 1.75,
                        fontWeight:
                            box.isBold ? FontWeight.w900 : FontWeight.w700,
                        decoration: box.isUnderline
                            ? TextDecoration.underline
                            : TextDecoration.none,
                        decorationThickness: box.isBold ? 2.2 : 1.3,
                        color: const Color(0xFF111111),
                        shadows: box.isBold
                            ? const [
                                Shadow(
                                  color: Color(0xFF111111),
                                  offset: Offset(0.35, 0),
                                ),
                                Shadow(
                                  color: Color(0xFF111111),
                                  offset: Offset(-0.35, 0),
                                ),
                              ]
                            : null,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
