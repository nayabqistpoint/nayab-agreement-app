import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/portable_image_ui.dart';

class CnicCopyA4SheetUi extends StatelessWidget {
  final Map<String, String> fieldValues;
  const CnicCopyA4SheetUi({super.key, required this.fieldValues});

  Widget _cardBox(String label, String? url) {
    final clean = url?.trim() ?? '';
    final hasImg = clean.isNotEmpty && clean != 'null';
    return Expanded(
      child: Container(
        height: 155,
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.black54, width: 1.3),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(7),
          child: hasImg
              ? PortableImageUi(pathOrUrl: clean, fit: BoxFit.contain)
              : Center(
                  child: Text(
                    label,
                    style: const TextStyle(fontSize: 13, color: Colors.black45, fontWeight: FontWeight.bold),
                  ),
                ),
        ),
      ),
    );
  }

  Widget _partySection({
    required String title,
    required String name,
    required String cnic,
    required String? frontUrl,
    required String? backUrl,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black45, width: 1.2),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AppColors.primaryEmerald)),
              Text('نام: $name  |  CNIC: $cnic', style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _cardBox('فرنٹ سائیڈ (Front)', frontUrl),
              const SizedBox(width: 14),
              _cardBox('بیک سائیڈ (Back)', backUrl),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final custName = fieldValues['کسٹمر کا نام'] ?? '';
    final custCnic = fieldValues['شناختی کارڈ'] ?? '';
    final guarName = fieldValues['ضامن کا نام'] ?? '';
    final guarCnic = fieldValues['ضامن شناختی کارڈ'] ?? '';
    final hasGuarantor = guarName.trim().isNotEmpty || (fieldValues['_guarantorCnicFrontUrl'] ?? '').isNotEmpty;

    return FittedBox(
      fit: BoxFit.contain,
      child: Container(
        width: 595.0,
        height: 842.0,
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(4),
          boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 12, offset: Offset(0, 4))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'نایاب قسط پوائنٹ — تصدیق شدہ شناختی کارڈ ریکارڈ',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.primaryEmerald),
            ),
            const Divider(height: 22, thickness: 1.5, color: Colors.black54),
            _partySection(
              title: '1. خریدار (کسٹمر) شناختی کارڈ',
              name: custName,
              cnic: custCnic,
              frontUrl: fieldValues['_customerCnicFrontUrl'],
              backUrl: fieldValues['_customerCnicBackUrl'],
            ),
            if (hasGuarantor) ...[
              const SizedBox(height: 24),
              _partySection(
                title: '2. ضامن (Guarantor) شناختی کارڈ',
                name: guarName,
                cnic: guarCnic,
                frontUrl: fieldValues['_guarantorCnicFrontUrl'],
                backUrl: fieldValues['_guarantorCnicBackUrl'],
              ),
            ],
            const Spacer(),
            const Text(
              'دستخط / انگوٹھا خریدار: ______________________        دستخط / انگوٹھا ضامن: ______________________',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
