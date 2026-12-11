import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/box_names.dart';
import '../../../core/database/hive_box_manager.dart';
import '../../pos_remote_control/services/pos_remote_config_service.dart';

class CounterAppBarUi extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback onOpenStockInventory;
  final VoidCallback onOpenPosRemote;
  final VoidCallback onOpenTvRemote;
  final VoidCallback onOpenCustomerDirectory;
  final VoidCallback onReset;

  const CounterAppBarUi({
    super.key,
    required this.onOpenStockInventory,
    required this.onOpenPosRemote,
    required this.onOpenTvRemote,
    required this.onOpenCustomerDirectory,
    required this.onReset,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: const Text(
        'نایاب قسط پوائنٹ - کاؤنٹر',
        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 19),
      ),
      backgroundColor: AppColors.primaryEmerald,
      foregroundColor: Colors.white,
      actions: [
        IconButton(
          icon: const Icon(Icons.inventory_2_outlined),
          tooltip: 'اسٹاک انٹری و مینجمنٹ',
          onPressed: onOpenStockInventory,
        ),
        IconButton(
          icon: const Icon(Icons.tv_rounded),
          tooltip: 'شو روم LED TV ریموٹ کنٹرول',
          onPressed: onOpenTvRemote,
        ),
        ValueListenableBuilder(
          valueListenable: HiveBoxManager.listenToBox(BoxNames.posDevicesBox),
          builder: (context, _, _) {
            final pendingDevices = PosRemoteConfigService.getRegisteredDevices()
                .where((d) =>
                    (d['status']?.toString() ?? 'PENDING').toUpperCase() ==
                    'PENDING')
                .length;
            return Stack(
              alignment: Alignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.tune_rounded),
                  tooltip: 'POS ریموٹ کنٹرول و ریٹس',
                  onPressed: onOpenPosRemote,
                ),
                if (pendingDevices > 0)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: AppColors.errorRed,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '$pendingDevices',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        IconButton(
          icon: const Icon(Icons.people_outline),
          tooltip: 'کسٹمر ڈائریکٹری',
          onPressed: onOpenCustomerDirectory,
        ),
        IconButton(
          icon: const Icon(Icons.refresh),
          tooltip: 'ری سیٹ',
          onPressed: onReset,
        ),
      ],
    );
  }
}