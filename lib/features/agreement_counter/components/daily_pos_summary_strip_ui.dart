import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/box_names.dart';
import '../../../core/database/hive_box_manager.dart';
import '../../pos_pending_orders/pos_pending_orders_page.dart';
import '../../pos_pending_orders/services/pos_pending_orders_service.dart';

class DailyPosSummaryStripUi extends StatelessWidget {
  const DailyPosSummaryStripUi({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: HiveBoxManager.listenToBox(BoxNames.shopOrdersBox),
      builder: (context, _, _) {
        final todayPrefix = DateTime.now().toIso8601String().split('T').first;
        final allOrders = PosPendingOrdersService.getAllOrders();

        int todayInstallmentCount = 0;
        int todayCashTotal = 0;
        int todayCashCount = 0;

        for (final o in allOrders) {
          final created = o['createdAt']?.toString() ?? '';
          if (!created.startsWith(todayPrefix)) continue;
          if (PosPendingOrdersService.isCashSaleRecord(o)) {
            todayCashCount++;
            todayCashTotal += (o['totalContractAmount'] as num?)?.toInt() ?? 0;
          } else {
            todayInstallmentCount++;
          }
        }

        return InkWell(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const PosPendingOrdersPage()),
          ),
          child: Container(
            margin: const EdgeInsets.fromLTRB(10, 4, 10, 2),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.deepForestEmerald, AppColors.primaryEmerald],
              ),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.goldHighlight, width: 1.1),
            ),
            child: Row(
              children: [
                const Icon(Icons.insights_rounded,
                    size: 16, color: AppColors.goldHighlight),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'آج کی کارکردگی: 🛒 $todayInstallmentCount قسط آرڈرز  •  💵 $todayCashCount نقد سیل (Rs. $todayCashTotal)',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}