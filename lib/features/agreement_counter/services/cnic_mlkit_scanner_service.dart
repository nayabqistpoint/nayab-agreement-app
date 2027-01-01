import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:google_mlkit_document_scanner/google_mlkit_document_scanner.dart';

class CnicMlkitScannerService {
  static bool get isSupported => !kIsWeb && Platform.isAndroid;

  static Future<String?> scanDocument({
    bool allowGalleryImport = true,
  }) async {
    if (!isSupported) return null;

    DocumentScanner? scanner;
    try {
      final options = DocumentScannerOptions(
        documentFormats: {DocumentFormat.jpeg},
        mode: ScannerMode.full,
        pageLimit: 1,
        isGalleryImport: allowGalleryImport,
      );
      scanner = DocumentScanner(options: options);
      final result = await scanner.scanDocument();
      final images = result.images;
      if (images != null && images.isNotEmpty) {
        return images.first;
      }
      return null;
    } catch (e) {
      debugPrint('ML Kit Document Scanner Error: $e');
      return null;
    } finally {
      await scanner?.close();
    }
  }
}