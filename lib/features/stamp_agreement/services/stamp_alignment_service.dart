import 'package:flutter/material.dart';

class StampAlignmentService {
  static void alignLine(TextEditingController controller, TextAlign align) {
    final text = controller.text;
    if (text.isEmpty) return;

    final sel = controller.selection;
    final cursor = sel.baseOffset < 0 ? text.length : sel.baseOffset.clamp(0, text.length);

    int lineStart = text.lastIndexOf('\n', cursor > 0 ? cursor - 1 : 0);
    lineStart = lineStart == -1 ? 0 : lineStart + 1;
    int lineEnd = text.indexOf('\n', cursor);
    if (lineEnd == -1) lineEnd = text.length;

    final currentLine = text.substring(lineStart, lineEnd);
    final cleanLine = currentLine
        .replaceFirst(RegExp(r'^\[(C|L|R)\]\s*'), '')
        .replaceFirst(RegExp(r'^[\u2003\s]+'), '');

    String updatedLine = cleanLine;
    if (align == TextAlign.center) {
      final pad = ((38 - cleanLine.length) / 2).round().clamp(4, 24);
      updatedLine = ('\u2003' * pad) + cleanLine;
    } else if (align == TextAlign.left) {
      final pad = (38 - cleanLine.length).clamp(8, 30);
      updatedLine = ('\u2003' * pad) + cleanLine;
    }

    final newText = text.replaceRange(lineStart, lineEnd, updatedLine);
    final newCursor = (lineStart + updatedLine.length).clamp(0, newText.length);

    controller.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newCursor),
    );
  }
}
