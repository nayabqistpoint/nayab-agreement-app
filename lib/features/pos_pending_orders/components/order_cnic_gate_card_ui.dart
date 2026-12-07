import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/box_names.dart';
import '../../../core/database/hive_box_manager.dart';
import '../../../core/network/connectivity_service.dart';
import '../../../core/services/cloudinary_storage_service.dart';
import '../../../core/time/time_status_service.dart';
import '../../../core/widgets/portable_image_ui.dart';
import '../../customer_detail/components/customer_media_viewer_modal_ui.dart';

class OrderCnicGateCardUi extends StatefulWidget {
  final Map<String, dynamic> order;
  final String title;
  final String frontKey;
  final String backKey;
  final String cnicForFolder;

  const OrderCnicGateCardUi({
    super.key,
    required this.order,
    required this.title,
    required this.frontKey,
    required this.backKey,
    required this.cnicForFolder,
  });

  @override
  State<OrderCnicGateCardUi> createState() => _OrderCnicGateCardUiState();
}

class _OrderCnicGateCardUiState extends State<OrderCnicGateCardUi> {
  bool _uploadingFront = false;
  bool _uploadingBack = false;

  Future<void> _captureAndSave(bool isFront, ImageSource source) async {
    final file = await ImagePicker().pickImage(source: source, imageQuality: 85);
    if (file == null) return;
    setState(() => isFront ? _uploadingFront = true : _uploadingBack = true);
    try {
      String finalUrl = kIsWeb
          ? 'data:image/jpeg;base64,${base64Encode(await file.readAsBytes())}'
          : file.path;
      if (await ConnectivityService.isOnline) {
        final cleanCnic = widget.cnicForFolder.replaceAll(RegExp(r'[^0-9]'), '');
        final up = await CloudinaryStorageService.uploadImageFile(
          filePath: finalUrl,
          subFolder: 'customers/${cleanCnic.isEmpty ? "counter_cnic" : cleanCnic}/cnic',
          customPublicId: '${widget.frontKey}_${DateTime.now().millisecondsSinceEpoch}',
        );
        if (up != null) finalUrl = up;
      }
      final orderId = widget.order['id']?.toString() ?? '';
      if (orderId.isNotEmpty) {
        final box = HiveBoxManager.getBox(BoxNames.shopOrdersBox);
        final raw = box.get(orderId);
        if (raw is Map) {
          final updated = Map<String, dynamic>.from(raw);
          updated[isFront ? widget.frontKey : widget.backKey] = finalUrl;
          updated['updatedAt'] = TimeStatusService.nowUtcIso();
          updated['isSynced'] = false;
          await HiveBoxManager.putBatch(boxName: BoxNames.shopOrdersBox, entries: {orderId: updated});
        }
      }
    } finally {
      if (mounted) setState(() => isFront ? _uploadingFront = false : _uploadingBack = false);
    }
  }

  Widget _slot(String label, String? rawUrl, bool isFront, bool isBusy) {
    final url = rawUrl?.trim() ?? '';
    final ok = url.isNotEmpty && url != 'null';
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: ok ? Colors.white : const Color(0xFFFEF2F2),
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: ok ? AppColors.primaryEmerald : AppColors.errorRed, width: 1.3),
        ),
        child: Column(
          children: [
            InkWell(
              onTap: ok ? () => CustomerMediaViewerModalUi.show(context, title: '${widget.title} ($label)', imagePath: url) : null,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(7),
                child: SizedBox(
                  height: 74,
                  width: double.infinity,
                  child: isBusy
                      ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
                      : (ok
                          ? PortableImageUi(pathOrUrl: url, fit: BoxFit.cover)
                          : Center(
                              child: Text(
                                '$label*\n(لازمی لگائیں)',
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w900, color: AppColors.errorRed),
                              ),
                            )),
                ),
              ),
            ),
            const SizedBox(height: 5),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                InkWell(
                  onTap: isBusy ? null : () => _captureAndSave(isFront, ImageSource.camera),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: AppColors.primaryEmerald, borderRadius: BorderRadius.circular(6)),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.camera_alt_rounded, size: 13, color: Colors.white),
                        SizedBox(width: 3),
                        Text('کیمرہ', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w900)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 5),
                InkWell(
                  onTap: isBusy ? null : () => _captureAndSave(isFront, ImageSource.gallery),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.warmTintEmerald,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: AppColors.primaryEmerald),
                    ),
                    child: const Icon(Icons.photo_library_outlined, size: 14, color: AppColors.primaryEmerald),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          _slot('فرنٹ سائیڈ', widget.order[widget.frontKey]?.toString(), true, _uploadingFront),
          const SizedBox(width: 8),
          _slot('بیک سائیڈ', widget.order[widget.backKey]?.toString(), false, _uploadingBack),
        ],
      ),
    );
  }
}
