import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import '../../agreement_counter/components/cnic_scanner_crop_dialog_ui.dart';
import '../../agreement_counter/services/cnic_mlkit_scanner_service.dart';

class HandoverMediaService {
  static final AudioRecorder _recorder = AudioRecorder();
  static final ImagePicker _picker = ImagePicker();

  static bool isPdfEntry(String path) {
    final lower = path.toLowerCase();
    return lower.endsWith('.pdf') || lower.startsWith('data:application/pdf');
  }

  static Future<List<String>> pickOrCapturePhotos({
    required BuildContext context,
    required ImageSource source,
    required bool useDocumentScanner,
  }) async {
    final List<String> added = [];
    try {
      if (source == ImageSource.camera &&
          useDocumentScanner &&
          CnicMlkitScannerService.isSupported) {
        final scanned = await CnicMlkitScannerService.scanDocument(
          allowGalleryImport: true,
        );
        if (scanned != null && scanned.isNotEmpty) {
          added.add(scanned);
        }
        return added;
      }

      if (source == ImageSource.gallery) {
        final files = await _picker.pickMultiImage(imageQuality: 85);
        for (final f in files) {
          String path = kIsWeb
              ? 'data:image/jpeg;base64,${base64Encode(await f.readAsBytes())}'
              : f.path;
          if (context.mounted) {
            final edited = await CnicScannerCropDialogUi.show(
              context,
              imagePathOrDataUrl: path,
              title: 'تصویر پری ویو، روٹیٹ و کراپ کریں',
            );
            if (edited != null && edited.isNotEmpty) {
              added.add(edited);
            }
          }
        }
      } else {
        final photo = await _picker.pickImage(
          source: ImageSource.camera,
          imageQuality: 85,
        );
        if (photo == null) return added;
        String path = kIsWeb
            ? 'data:image/jpeg;base64,${base64Encode(await photo.readAsBytes())}'
            : photo.path;
        if (context.mounted) {
          final edited = await CnicScannerCropDialogUi.show(
            context,
            imagePathOrDataUrl: path,
            title: 'سائن شدہ صفحہ ایڈجسٹ و سیدھا کریں',
          );
          if (edited != null && edited.isNotEmpty) path = edited;
        }
        added.add(path);
      }
    } catch (_) {}
    return added;
  }

  static Future<List<String>> pickPdfFiles() async {
    final List<String> added = [];
    try {
      final res = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        allowMultiple: true,
        withData: kIsWeb,
      );
      if (res == null || res.files.isEmpty) return added;
      for (final f in res.files) {
        if (kIsWeb && f.bytes != null) {
          added.add('data:application/pdf;base64,${base64Encode(f.bytes!)}');
        } else if (f.path != null && f.path!.isNotEmpty) {
          added.add(f.path!);
        }
      }
    } catch (_) {}
    return added;
  }

  static Future<String?> editExistingPhoto({
    required BuildContext context,
    required String path,
    required int index,
  }) async {
    if (isPdfEntry(path)) return null;
    return await CnicScannerCropDialogUi.show(
      context,
      imagePathOrDataUrl: path,
      title: 'صفحہ #${index + 1} پری ویو، روٹیٹ و کراپ',
    );
  }

  static Future<String?> startAudioRecording() async {
    try {
      if (await _recorder.hasPermission()) {
        String path = '';
        if (!kIsWeb) {
          final dir = await getApplicationDocumentsDirectory();
          path = '${dir.path}/handover_audio_${DateTime.now().millisecondsSinceEpoch}.m4a';
        }
        await _recorder.start(
          const RecordConfig(encoder: AudioEncoder.aacLc),
          path: path,
        );
        return path;
      }
    } catch (_) {}
    return null;
  }

  static Future<String?> stopAudioRecording() async {
    try {
      return await _recorder.stop();
    } catch (_) {
      return null;
    }
  }

  static Future<String?> captureOrPickVideo(ImageSource source) async {
    try {
      final video = await _picker.pickVideo(
        source: source,
        maxDuration: const Duration(minutes: 5),
      );
      return video?.path;
    } catch (_) {
      return null;
    }
  }
}


