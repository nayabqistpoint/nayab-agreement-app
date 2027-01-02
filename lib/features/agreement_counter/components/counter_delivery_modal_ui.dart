import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/constants/app_colors.dart';
import '../services/cnic_mlkit_scanner_service.dart';
import 'cnic_scanner_crop_dialog_ui.dart';

class CounterDeliveryModalUi extends StatelessWidget {
  final String dealId;
  final String customerName;
  final List<String> deliveryPhotoPaths;
  final List<String> signedDocPhotoPaths;
  final ValueChanged<List<String>> onDeliveryPhotosChanged;
  final ValueChanged<List<String>> onSignedDocPhotosChanged;
  final VoidCallback onDone;

  const CounterDeliveryModalUi({
    super.key,
    required this.dealId,
    required this.customerName,
    required this.deliveryPhotoPaths,
    required this.signedDocPhotoPaths,
    required this.onDeliveryPhotosChanged,
    required this.onSignedDocPhotosChanged,
    required this.onDone,
  });

  bool _isPdfEntry(String path) {
    final lower = path.toLowerCase();
    return lower.endsWith('.pdf') || lower.startsWith('data:application/pdf');
  }

  Future<void> _addPhoto({
    required BuildContext context,
    required List<String> currentList,
    required ValueChanged<List<String>> onChanged,
    required ImageSource source,
    required bool useDocumentScanner,
  }) async {
    try {
      final updated = List<String>.from(currentList);
      if (source == ImageSource.camera && useDocumentScanner) {
        if (CnicMlkitScannerService.isSupported) {
          final scanned = await CnicMlkitScannerService.scanDocument(
            allowGalleryImport: true,
          );
          if (scanned != null && scanned.isNotEmpty) {
            updated.add(scanned);
            onChanged(updated);
          }
          return;
        }
      }

      final picker = ImagePicker();
      if (source == ImageSource.gallery) {
        final files = await picker.pickMultiImage(imageQuality: 85);
        if (files.isEmpty) return;
        for (final f in files) {
          if (kIsWeb) {
            final bytes = await f.readAsBytes();
            updated.add('data:image/jpeg;base64,${base64Encode(bytes)}');
          } else {
            updated.add(f.path);
          }
        }
        onChanged(updated);
      } else {
        final photo = await picker.pickImage(
          source: ImageSource.camera,
          imageQuality: 85,
        );
        if (photo == null) return;
        String path = kIsWeb
            ? 'data:image/jpeg;base64,${base64Encode(await photo.readAsBytes())}'
            : photo.path;
        if (useDocumentScanner && context.mounted) {
          final edited = await CnicScannerCropDialogUi.show(
            context,
            imagePathOrDataUrl: path,
            title: 'سائن شدہ صفحہ ایڈجسٹ و سیدھا کریں',
          );
          if (edited != null && edited.isNotEmpty) path = edited;
        }
        updated.add(path);
        onChanged(updated);
      }
    } catch (_) {}
  }

  Future<void> _pickPdf({
    required List<String> currentList,
    required ValueChanged<List<String>> onChanged,
  }) async {
    try {
      final res = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        allowMultiple: true,
        withData: kIsWeb,
      );
      if (res == null || res.files.isEmpty) return;
      final updated = List<String>.from(currentList);
      for (final f in res.files) {
        if (kIsWeb && f.bytes != null) {
          updated.add('data:application/pdf;base64,${base64Encode(f.bytes!)}');
        } else if (f.path != null && f.path!.isNotEmpty) {
          updated.add(f.path!);
        }
      }
      onChanged(updated);
    } catch (_) {}
  }

  Future<void> _editExistingPhoto({
    required BuildContext context,
    required List<String> currentList,
    required int index,
    required ValueChanged<List<String>> onChanged,
  }) async {
    final path = currentList[index];
    if (_isPdfEntry(path)) return;
    final edited = await CnicScannerCropDialogUi.show(
      context,
      imagePathOrDataUrl: path,
      title: 'صفحہ #${index + 1} پری ویو، روٹیٹ و کراپ',
    );
    if (edited != null && edited.isNotEmpty) {
      final updated = List<String>.from(currentList);
      updated[index] = edited;
      onChanged(updated);
    }
  }

  Widget _buildImageContent(String path) {
    if (_isPdfEntry(path)) {
      return Container(
        color: const Color(0xFFFEF2F2),
        alignment: Alignment.center,
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.picture_as_pdf_rounded, color: Colors.red, size: 30),
            SizedBox(height: 2),
            Text(
              'PDF',
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w900,
                color: Colors.red,
              ),
            ),
          ],
        ),
      );
    }
    if (path.startsWith('data:image')) {
      try {
        final commaIdx = path.indexOf(',');
        final bytes = base64Decode(path.substring(commaIdx + 1));
        return Image.memory(bytes, fit: BoxFit.cover);
      } catch (_) {
        return const Center(
          child: Icon(Icons.broken_image_outlined, color: Colors.red),
        );
      }
    }
    return Image.network(
      path,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => const Center(
        child: Icon(
          Icons.check_circle,
          color: AppColors.successGreen,
          size: 30,
        ),
      ),
    );
  }

  Widget _buildMultiPhotoSection({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required List<String> photos,
    required ValueChanged<List<String>> onChanged,
    bool enableScannerAndPdf = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: photos.isNotEmpty
              ? AppColors.successGreen
              : Colors.grey.shade300,
          width: photos.isNotEmpty ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, size: 19, color: AppColors.primaryEmerald),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$title (${photos.length})',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              OutlinedButton.icon(
                onPressed: () => _addPhoto(
                  context: context,
                  currentList: photos,
                  onChanged: onChanged,
                  source: ImageSource.camera,
                  useDocumentScanner: enableScannerAndPdf,
                ),
                icon: Icon(
                  enableScannerAndPdf
                      ? Icons.document_scanner_rounded
                      : Icons.camera_alt_outlined,
                  size: 15,
                ),
                label: Text(
                  enableScannerAndPdf ? 'اسکین / کیمرہ' : 'کیمرہ',
                  style: const TextStyle(fontSize: 11.5),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primaryEmerald,
                  side: const BorderSide(color: AppColors.primaryEmerald),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  visualDensity: VisualDensity.compact,
                ),
              ),
              ElevatedButton.icon(
                onPressed: () => _addPhoto(
                  context: context,
                  currentList: photos,
                  onChanged: onChanged,
                  source: ImageSource.gallery,
                  useDocumentScanner: enableScannerAndPdf,
                ),
                icon: const Icon(Icons.photo_library_outlined, size: 15),
                label: const Text('گیلری', style: TextStyle(fontSize: 11.5)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryEmerald,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  visualDensity: VisualDensity.compact,
                ),
              ),
              if (enableScannerAndPdf)
                ElevatedButton.icon(
                  onPressed: () => _pickPdf(
                    currentList: photos,
                    onChanged: onChanged,
                  ),
                  icon: const Icon(Icons.picture_as_pdf_rounded, size: 15),
                  label: const Text('PDF فائل', style: TextStyle(fontSize: 11.5)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.shade700,
                    foregroundColor: Colors.white,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    visualDensity: VisualDensity.compact,
                  ),
                ),
            ],
          ),
          if (photos.isNotEmpty) ...[
            const SizedBox(height: 8),
            SizedBox(
              height: 80,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: photos.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (ctx, idx) {
                  final path = photos[idx];
                  final isPdf = _isPdfEntry(path);
                  return Stack(
                    children: [
                      InkWell(
                        onTap: isPdf
                            ? null
                            : () => _editExistingPhoto(
                                  context: context,
                                  currentList: photos,
                                  index: idx,
                                  onChanged: onChanged,
                                ),
                        borderRadius: BorderRadius.circular(8),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            width: 76,
                            height: 76,
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: isPdf
                                    ? Colors.red.shade400
                                    : AppColors.primaryEmerald,
                                width: 1.2,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: _buildImageContent(path),
                          ),
                        ),
                      ),
                      if (!isPdf)
                        Positioned(
                          bottom: 2,
                          right: 2,
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Icon(
                              Icons.crop_rotate_rounded,
                              size: 11,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      Positioned(
                        top: 2,
                        left: 2,
                        child: GestureDetector(
                          onTap: () {
                            final updated = List<String>.from(photos)
                              ..removeAt(idx);
                            onChanged(updated);
                          },
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close,
                              size: 12,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Padding(
        padding: const EdgeInsets.all(18.0),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.verified_user_outlined,
                    color: AppColors.successGreen,
                    size: 24,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'موبائل حوالگی لاگ: $customerName',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Text(
                'معاہدہ پرنٹ ہونے کے بعد گاہک کی موبائل وصولی اور سائن شدہ اسٹامپ پیپر کے تمام صفحات (اسکین/تصاویر یا PDF) شامل کر کے محفوظ کریں:',
                style: TextStyle(fontSize: 12.5, color: Colors.black87),
              ),
              const SizedBox(height: 12),
              _buildMultiPhotoSection(
                context: context,
                title: 'موبائل وصولی تصاویر',
                subtitle: 'موبائل باکس اور گاہک کی وصولی فوٹوز (کوئی حد نہیں)',
                icon: Icons.camera_alt_outlined,
                photos: deliveryPhotoPaths,
                onChanged: onDeliveryPhotosChanged,
                enableScannerAndPdf: false,
              ),
              const SizedBox(height: 10),
              _buildMultiPhotoSection(
                context: context,
                title: 'سائن شدہ اسٹامپ و دستاویزات',
                subtitle:
                    'Google ML Kit اسکین (سیدھا + کراپ)، PDF فائل یا جتنی مرضی تصاویر — تھمب نیل پر کلک کر کے ایڈٹ کریں',
                icon: Icons.document_scanner_outlined,
                photos: signedDocPhotoPaths,
                onChanged: onSignedDocPhotosChanged,
                enableScannerAndPdf: true,
              ),
              const SizedBox(height: 16),
              if (deliveryPhotoPaths.isEmpty || signedDocPhotoPaths.where((p) => !_isPdfEntry(p)).isEmpty)
                Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF2F2),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.errorRed),
                  ),
                  child: const Text(
                    '* موبائل وصولی اور سائن شدہ دستاویزات دونوں میں کم از کم 1، 1 تصویر لازمی ہے (PDF آپشنل ہے)',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.errorRed,
                    ),
                  ),
                ),
              ElevatedButton(
                onPressed: (deliveryPhotoPaths.isNotEmpty &&
                        signedDocPhotoPaths.any((p) => !_isPdfEntry(p)))
                    ? onDone
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryEmerald,
                  disabledBackgroundColor: Colors.grey.shade400,
                  foregroundColor: Colors.white,
                  disabledForegroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'مکمل اور محفوظ کریں',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}