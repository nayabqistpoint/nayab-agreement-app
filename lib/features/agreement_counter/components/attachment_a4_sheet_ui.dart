import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/portable_image_ui.dart';

class AttachmentA4SheetUi extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final custName = fieldValues['کسٹمر کا نام']?.trim() ?? '';
    final custCnic = fieldValues['شناختی کارڈ']?.trim() ?? '';
    final today = DateTime.now().toIso8601String().split('T').first;

    return FittedBox(
      fit: BoxFit.contain,
      child: Container(
        width: 595.0,
        height: 842.0,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(4),
          boxShadow: const [
            BoxShadow(color: Colors.black26, blurRadius: 12, offset: Offset(0, 4)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'نایاب قسط پوائنٹ — اضافی ثبوت / منسلک دستاویز ($attachmentIndex از $totalAttachments)',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: AppColors.primaryEmerald,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'نام: ${custName.isNotEmpty ? custName : "__________"}   |   CNIC: ${custCnic.isNotEmpty ? custCnic : "__________"}   |   تاریخ: $today',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
            const Divider(height: 18, thickness: 1.4, color: Colors.black54),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.black45, width: 1.2),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: PortableImageUi(
                    pathOrUrl: imagePath,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'دستخط / انگوٹھا خریدار: ______________________        تصدیق کردہ نایاب قسط پوائنٹ: ______________________',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}