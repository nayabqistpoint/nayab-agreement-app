import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/portable_image_ui.dart';
import '../models/cnic_card_slot_model.dart';

class CnicCopyA4SheetUi extends StatelessWidget {
  final Map<String, String> fieldValues;
  final String? headerTitle;
  final String? footerText;
  final bool showFooter;
  final List<CnicCardSlotModel>? customCards;

  const CnicCopyA4SheetUi({
    super.key,
    required this.fieldValues,
    this.headerTitle,
    this.footerText,
    this.showFooter = true,
    this.customCards,
  });

  List<CnicCardSlotModel> _resolveCards() {
    if (customCards != null && customCards!.isNotEmpty) return customCards!;

    final List<CnicCardSlotModel> list = [];
    final custName = fieldValues['کسٹمر کا نام']?.trim() ?? '';
    final custCnic = fieldValues['شناختی کارڈ']?.trim() ?? '';
    final custF = fieldValues['_customerCnicFrontUrl'];
    final custB = fieldValues['_customerCnicBackUrl'];
    if (custName.isNotEmpty || custCnic.isNotEmpty || (custF ?? '').isNotEmpty) {
      list.add(CnicCardSlotModel(
        id: 'cust',
        title: '1. خریدار (کسٹمر) شناختی کارڈ',
        name: custName,
        cnic: custCnic,
        frontUrl: custF,
        backUrl: custB,
      ));
    }

    final guarName = fieldValues['ضامن کا نام']?.trim() ?? '';
    final guarCnic = fieldValues['ضامن شناختی کارڈ']?.trim() ?? '';
    final guarF = fieldValues['_guarantorCnicFrontUrl'];
    final guarB = fieldValues['_guarantorCnicBackUrl'];
    if (guarName.isNotEmpty || guarCnic.isNotEmpty || (guarF ?? '').isNotEmpty) {
      list.add(CnicCardSlotModel(
        id: 'guar',
        title: '2. ضامن (Guarantor) شناختی کارڈ',
        name: guarName,
        cnic: guarCnic,
        frontUrl: guarF,
        backUrl: guarB,
      ));
    }

    // اگر بکٹ خالی ہو تو A4 پر 3 خالی CNIC ٹیمپلیٹ باکسز دکھائیں
    if (list.isEmpty) {
      return [
        CnicCardSlotModel(
          id: 'tpl_1',
          title: '1. خریدار (کسٹمر) شناختی کارڈ',
        ),
        CnicCardSlotModel(
          id: 'tpl_2',
          title: '2. ضامن (Guarantor) شناختی کارڈ',
        ),
        CnicCardSlotModel(
          id: 'tpl_3',
          title: '3. گواہ / اضافی شناختی کارڈ',
        ),
      ];
    }

    return list;
  }

  Widget _cardBox(String label, String? url) {
    final clean = url?.trim() ?? '';
    final hasImg = clean.isNotEmpty && clean != 'null';
    return Expanded(
      child: Container(
        height: 150,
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
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.black45,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cards = _resolveCards();
    final effectiveHeader =
        (headerTitle != null && headerTitle!.trim().isNotEmpty)
            ? headerTitle!.trim()
            : 'نایاب قسط پوائنٹ — تصدیق شدہ شناختی کارڈ ریکارڈ';
    final effectiveFooter =
        (footerText != null && footerText!.trim().isNotEmpty)
            ? footerText!.trim()
            : 'دستخط / انگوٹھا خریدار: ______________________        دستخط / انگوٹھا ضامن: ______________________';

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
              effectiveHeader,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w900,
                color: AppColors.primaryEmerald,
              ),
            ),
            const Divider(height: 18, thickness: 1.4, color: Colors.black54),
            ...cards.map(
              (c) => Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(10),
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
                        Text(
                          c.title,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w900,
                            color: AppColors.primaryEmerald,
                          ),
                        ),
                        if (c.name.isNotEmpty || c.cnic.isNotEmpty)
                          Text(
                            'نام: ${c.name}  |  CNIC: ${c.cnic}',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _cardBox('فرنٹ سائیڈ (Front)', c.frontUrl),
                        const SizedBox(width: 12),
                        _cardBox('بیک سائیڈ (Back)', c.backUrl),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const Spacer(),
            if (showFooter)
              Text(
                effectiveFooter,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
