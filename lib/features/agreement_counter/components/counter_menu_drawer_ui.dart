import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../recycle_bin/recycle_bin_page.dart';
import '../../recycle_bin/services/recycle_bin_service.dart';

class CounterMenuDrawerUi extends StatelessWidget {
  final int pendingDevicesCount;
  final int attachmentCount;
  final VoidCallback onOpenStockInventory;
  final VoidCallback onOpenPosRemote;
  final VoidCallback onOpenCustomerDirectory;
  final VoidCallback onOpenBucket;
  final VoidCallback onOpenDeliveryModal;
  final VoidCallback onClearAttachments;

  const CounterMenuDrawerUi({
    super.key,
    required this.pendingDevicesCount,
    required this.attachmentCount,
    required this.onOpenStockInventory,
    required this.onOpenPosRemote,
    required this.onOpenCustomerDirectory,
    required this.onOpenBucket,
    required this.onOpenDeliveryModal,
    required this.onClearAttachments,
  });

  Widget _tile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    int badge = 0,
    Color? iconColor,
  }) {
    return ListTile(
      leading: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: (iconColor ?? AppColors.primaryEmerald).withAlpha(24),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor ?? AppColors.primaryEmerald),
          ),
          if (badge > 0)
            Positioned(
              top: -4,
              left: -4,
              child: Container(
                padding: const EdgeInsets.all(5),
                decoration: const BoxDecoration(
                  color: AppColors.errorRed,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '$badge',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
        ],
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w900,
          fontSize: 15,
          color: AppColors.textDark,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
      ),
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Drawer(width: MediaQuery.of(context).size.width * 0.58,
        backgroundColor: AppColors.backgroundLight,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                color: AppColors.primaryEmerald,
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'نایاب قسط پوائنٹ',
                      style: TextStyle(
                        color: AppColors.goldHighlight,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'کاؤنٹر ٹولز و مینجمنٹ مینو',
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  children: [
                    _tile(
                      icon: Icons.inventory_2_outlined,
                      title: 'اسٹاک انٹری و مینجمنٹ',
                      subtitle: 'نیا اسٹاک، IMEI، اور فروخت شدہ ریکارڈ',
                      onTap: () {
                        Navigator.pop(context);
                        onOpenStockInventory();
                      },
                    ),
                    _tile(
                      icon: Icons.tune_rounded,
                      title: 'POS ریموٹ کنٹرول و ریٹس',
                      subtitle: 'نرخ، سیکیورٹی، اور ڈیوائس منظوری',
                      badge: pendingDevicesCount,
                      onTap: () {
                        Navigator.pop(context);
                        onOpenPosRemote();
                      },
                    ),
                    _tile(
                      icon: Icons.people_outline,
                      title: 'کسٹمر و ضامن ڈائریکٹری',
                      subtitle: 'تمام صارفین کے پروفائلز اور پرانے معاہدات',
                      onTap: () {
                        Navigator.pop(context);
                        onOpenCustomerDirectory();
                      },
                    ),
                    _tile(
                      icon: Icons.delete_sweep_outlined,
                      title: 'ری سائیکل بن (30 دن)',
                      subtitle: 'حذف شدہ اسٹاک، معاہدات اور پروفائلز بحال کریں',
                      badge: RecycleBinService.totalDeletedCount(),
                      iconColor: Colors.brown.shade700,
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const RecycleBinPage()),
                        );
                      },
                    ),
                    const Divider(),
                    _tile(
                      icon: Icons.assignment_outlined,
                      title: 'معلومات کی بالٹی (Data Bucket)',
                      subtitle: 'معاہدے کی تمام فیلڈز دیکھیں یا ترمیم کریں',
                      onTap: () {
                        Navigator.pop(context);
                        onOpenBucket();
                      },
                    ),
                    _tile(
                      icon: Icons.camera_alt_outlined,
                      title: 'موبائل حوالگی و سائن شدہ اسٹامپ',
                      subtitle: 'تصاویر محفوظ کر کے آرڈر مکمل کریں',
                      iconColor: Colors.amber.shade900,
                      onTap: () {
                        Navigator.pop(context);
                        onOpenDeliveryModal();
                      },
                    ),
                    if (attachmentCount > 0)
                      _tile(
                        icon: Icons.delete_sweep_outlined,
                        title: 'اضافی ثبوت صاف کریں ($attachmentCount)',
                        subtitle: 'منسلک اسکرین شاٹس/تصاویر ہٹائیں',
                        iconColor: AppColors.errorRed,
                        onTap: () {
                          Navigator.pop(context);
                          onClearAttachments();
                        },
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}