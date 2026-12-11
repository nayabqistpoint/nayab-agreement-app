import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/portable_image_ui.dart';
import '../tv_remote_controller.dart';

class TvStockVisibilityConfigUi extends StatelessWidget {
  final TvRemoteController controller;
  const TvStockVisibilityConfigUi({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final stockList = controller.getActiveStockForTv();
    if (stockList.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.cardSurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.borderLight),
        ),
        child: const Text(
          'اس وقت اسٹاک میں کوئی دستیاب آئٹم موجود نہیں ہے۔ پہلے اسٹاک انٹری کریں۔',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
        ),
      );
    }

    final int visibleCount = stockList
        .where((item) =>
            !controller.hiddenItemIds.contains(item['id']?.toString() ?? ''))
        .length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.warmTintEmerald,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.emeraldPillBorder),
          ),
          child: Text(
            '📺 کل ${stockList.length} آئٹمز میں سے $visibleCount آئٹمز اس وقت TV شو روم اسکرین پر لائیو دکھائے جا رہے ہیں:',
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w900,
              color: AppColors.primaryEmerald,
            ),
          ),
        ),
        const SizedBox(height: 8),
        ...stockList.map((item) {
          final id = item['id']?.toString() ?? '';
          final name = item['itemName']?.toString() ?? 'آئٹم';
          final specs =
              (item['specsSummary'] ?? item['ramRom'] ?? '').toString();
          final price = item['salePrice']?.toString() ?? '0';
          final imgs = (item['images'] as List?)
                  ?.map((e) => e.toString())
                  .where((e) => e.isNotEmpty)
                  .toList() ??
              [];
          final bool isVisibleOnTv = !controller.hiddenItemIds.contains(id);

          return Container(
            margin: const EdgeInsets.only(bottom: 7),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              color: isVisibleOnTv ? Colors.white : Colors.grey.shade100,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isVisibleOnTv
                    ? AppColors.primaryEmerald
                    : Colors.grey.shade300,
                width: isVisibleOnTv ? 1.3 : 1.0,
              ),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    width: 48,
                    height: 52,
                    child: PortableImageUi(
                      pathOrUrl: imgs.isNotEmpty ? imgs.first : '',
                      fit: BoxFit.cover,
                      fallbackIcon: Icons.smartphone_rounded,
                      fallbackIconSize: 28,
                    ),
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$name ${specs.isNotEmpty ? "($specs)" : ""}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: isVisibleOnTv
                              ? AppColors.textDark
                              : Colors.black45,
                        ),
                      ),
                      Text(
                        'ID: $id  •  نقد قیمت: Rs. $price (${imgs.length} تصاویر)',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: isVisibleOnTv,
                  activeTrackColor: AppColors.primaryEmerald,
                  onChanged: (val) =>
                      controller.toggleStockVisibilityOnTv(id, val),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}