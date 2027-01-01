import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class CounterModuleTabsUi extends StatelessWidget {
  final VoidCallback onOpenStampStudio;
  final VoidCallback? onOpenPendingOrders;
  final int pendingCount;

  const CounterModuleTabsUi({
    super.key,
    required this.onOpenStampStudio,
    this.onOpenPendingOrders,
    this.pendingCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade200),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: onOpenStampStudio,
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                decoration: BoxDecoration(
                  color: AppColors.primaryEmerald.withAlpha(18),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.primaryEmerald.withAlpha(90),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.description_rounded,
                      size: 18,
                      color: AppColors.primaryEmerald,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'ای-اسٹامپ اسٹوڈیو',
                      style: TextStyle(
                        fontFamily: 'JameelNoori',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryEmerald,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
