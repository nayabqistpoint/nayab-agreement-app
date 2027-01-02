import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/portable_image_ui.dart';

class AttachmentA4SheetUi extends StatefulWidget {
  final String imagePath;
  final int attachmentIndex;
  final int totalAttachments;
  final Map<String, String> fieldValues;
  const AttachmentA4SheetUi({
    super.key,
    required this.imagePath,
    required this.attachmentIndex,
    required this.totalAttachments,
    required this.fieldValues,
  });

  @override
  State<AttachmentA4SheetUi> createState() => _AttachmentA4SheetUiState();
}

class _AttachmentA4SheetUiState extends State<AttachmentA4SheetUi> {
  Future<List<Uint8List>>? _pdfPagesFuture;

  bool get _isPdf {
    final lower = widget.imagePath.toLowerCase();
    return lower.endsWith('.pdf') || lower.startsWith('data:application/pdf');
  }

  @override
  void initState() {
    super.initState();
    if (_isPdf) _pdfPagesFuture = _renderAllPdfPages(widget.imagePath);
  }

  @override
  void didUpdateWidget(covariant AttachmentA4SheetUi oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imagePath != widget.imagePath) {
      _pdfPagesFuture = _isPdf ? _renderAllPdfPages(widget.imagePath) : null;
    }
  }

  Future<List<Uint8List>> _renderAllPdfPages(String pathOrData) async {
    final List<Uint8List> pages = [];
    try {
      Uint8List pdfBytes;
      if (pathOrData.startsWith('data:application/pdf')) {
        final idx = pathOrData.indexOf(',');
        if (idx == -1) return pages;
        pdfBytes = base64Decode(pathOrData.substring(idx + 1));
      } else {
        if (kIsWeb) return pages;
        pdfBytes = await File(pathOrData).readAsBytes();
      }
      await for (final page in Printing.raster(pdfBytes, dpi: 150)) {
        pages.add(await page.toPng());
      }
    } catch (_) {}
    return pages;
  }

  Widget _a4Frame(Widget child) {
    return FittedBox(
      fit: BoxFit.contain,
      child: Container(
        width: 595.0,
        height: 842.0,
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(4),
          boxShadow: const [
            BoxShadow(color: Colors.black26, blurRadius: 12, offset: Offset(0, 4)),
          ],
        ),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_isPdf) {
      return _a4Frame(
        PortableImageUi(
          pathOrUrl: widget.imagePath,
          fit: BoxFit.contain,
        ),
      );
    }

    return FutureBuilder<List<Uint8List>>(
      future: _pdfPagesFuture,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return _a4Frame(
            const Center(
              child: CircularProgressIndicator(color: AppColors.primaryEmerald),
            ),
          );
        }
        final pages = snap.data ?? const [];
        if (pages.isEmpty) {
          return _a4Frame(
            const Center(
              child: Icon(Icons.picture_as_pdf_rounded, size: 70, color: Colors.red),
            ),
          );
        }
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(pages.length, (i) {
            return Padding(
              padding: EdgeInsets.only(bottom: i == pages.length - 1 ? 0 : 8.0),
              child: _a4Frame(
                Image.memory(pages[i], fit: BoxFit.contain),
              ),
            );
          }),
        );
      },
    );
  }
}