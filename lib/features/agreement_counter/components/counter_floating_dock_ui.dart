import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class CounterFloatingDockUi extends StatelessWidget {
  final int pendingOrdersCount;
  final int unreadCashCount;
  final int attachmentCount;
  final bool isCompleted;
  final VoidCallback onOpenPosOrders;
  final VoidCallback onOpenStampStudio;
  final VoidCallback onOpenCnicStudio;
  final VoidCallback onAddAttachment;
  final VoidCallback onOpenPrintMenu;

  const CounterFloatingDockUi({
    super.key,
    required this.pendingOrdersCount,
    required this.unreadCashCount,
    required this.attachmentCount,
    required this.isCompleted,
    required this.onOpenPosOrders,
    required this.onOpenStampStudio,
    required this.onOpenCnicStudio,
    required this.onAddAttachment,
    required this.onOpenPrintMenu,
  });

  Widget _dockItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    int badgeCount = 0,
    Color badgeColor = AppColors.errorRed,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(icon, size: 22, color: AppColors.primaryEmerald),
                  if (badgeCount > 0)
                    Positioned(
                      top: -5,
                      left: -8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 5, vertical: 1),
                        decoration: BoxDecoration(
                          color: badgeColor,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.white, width: 1.2),
                        ),
                        child: Text(
                          '$badgeCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalPosBadge = pendingOrdersCount + unreadCashCount;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
        child: Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: AppColors.emeraldPillBorder,
                    width: 1.3,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.10),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    _dockItem(
                      icon: Icons.receipt_long_rounded,
                      label: 'POS آرڈرز',
                      badgeCount: totalPosBadge,
                      badgeColor: unreadCashCount > 0
                          ? AppColors.pendingOrange
                          : AppColors.primaryEmerald,
                      onTap: onOpenPosOrders,
                    ),
                    _dockItem(
                      icon: Icons.description_rounded,
                      label: 'اسٹامپ',
                      onTap: onOpenStampStudio,
                    ),
                    _dockItem(
                      icon: Icons.badge_rounded,
                      label: 'CNIC',
                      onTap: onOpenCnicStudio,
                    ),
                    _dockItem(
                      icon: Icons.add_photo_alternate_rounded,
                      label: 'اضافی ثبوت',
                      badgeCount: attachmentCount,
                      badgeColor: AppColors.primaryEmerald,
                      onTap: onAddAttachment,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            InkWell(
              onTap: onOpenPrintMenu,
              borderRadius: BorderRadius.circular(18),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
                decoration: BoxDecoration(
                  color: AppColors.goldHighlight,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: AppColors.primaryEmerald,
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.16),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isCompleted
                          ? Icons.verified_rounded
                          : Icons.print_rounded,
                      size: 22,
                      color: AppColors.textDark,
                    ),
                    const Text(
                      'پرنٹ و محفوظ',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textDark,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}