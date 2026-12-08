import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/image_rotation_service.dart';
import '../../../core/widgets/portable_image_ui.dart';

class CustomerMediaViewerModalUi extends StatefulWidget {
  final String title;
  final String imagePath;

  const CustomerMediaViewerModalUi({
    super.key,
    required this.title,
    required this.imagePath,
  });

  static void show(
    BuildContext context, {
    required String title,
    required String imagePath,
  }) {
    showDialog(
      context: context,
      builder: (_) =>
          CustomerMediaViewerModalUi(title: title, imagePath: imagePath),
    );
  }

  @override
  State<CustomerMediaViewerModalUi> createState() =>
      _CustomerMediaViewerModalUiState();
}

class _CustomerMediaViewerModalUiState
    extends State<CustomerMediaViewerModalUi> {
  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Dialog(
        backgroundColor: Colors.black,
        insetPadding: const EdgeInsets.all(10),
        child: Stack(
          alignment: Alignment.topRight,
          children: [
            Center(
              child: InteractiveViewer(
                minScale: 0.8,
                maxScale: 4.0,
                child: PortableImageUi(
                  pathOrUrl: widget.imagePath,
                  fit: BoxFit.contain,
                  fallbackIcon: Icons.broken_image_outlined,
                  fallbackIconSize: 64,
                  fallbackColor: Colors.white70,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              color: Colors.black54,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.rotate_90_degrees_cw_rounded,
                      color: AppColors.goldHighlight,
                    ),
                    tooltip: 'تصویر 90 ڈگری گھمائیں',
                    onPressed: () => ImageRotationService.rotateAndAutoSave(widget.imagePath),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}