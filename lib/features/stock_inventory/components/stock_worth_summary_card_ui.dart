import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../services/stock_inventory_storage_service.dart';

class StockWorthSummaryCardUi extends StatelessWidget {
  final StockList allStockItems;

  const StockWorthSummaryCardUi({
    super.key,
    required this.allStockItems,
  });

  bool _isPhysicalStockUnit(StockMap item) {
    final st =
        (item['status']?.toString() ?? 'AVAILABLE').trim().toUpperCase();
    if (st != 'AVAILABLE' && st != 'RESERVED') return false;
    if (item['isOnOrder'] == true || item['isCustomEstimate'] == true) {
      return false;
    }
    // کسٹم یا آن-ڈیمانڈ آرڈر جو ابھی بازار سے خریدا نہیں گیا اسے فزیکل اسٹاک میں نہ گنیں
    if (item['needsPurchaseVerification'] == true) {
      return false;
    }
    return true;
  }

  Widget _categoryBreakdownBox({
    required String iconEmoji,
    required String title,
    required int availCount,
    required int availWorth,
    required int reservedCount,
    required int reservedWorth,
  }) {
    final int totalCount = availCount + reservedCount;
    final int totalWorth = availWorth + reservedWorth;
    return Container(
      margin: const EdgeInsets.only(bottom: 7),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.warmSubtleSurface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderLight, width: 1.1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '$iconEmoji $title ($totalCount پیسز):',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textDark,
                  ),
                ),
              ),
              Text(
                'Rs. $totalWorth',
                style: const TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w900,
                  color: AppColors.primaryEmerald,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Text(
                  '✅ موجود: $availCount (Rs. $availWorth)',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.successGreen,
                  ),
                ),
              ),
              Text(
                '🔒 بُک شدہ: $reservedCount (Rs. $reservedWorth)',
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.pendingOrange,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    int mobAvailCount = 0;
    int mobAvailWorth = 0;
    int mobResCount = 0;
    int mobResWorth = 0;

    int genAvailCount = 0;
    int genAvailWorth = 0;
    int genResCount = 0;
    int genResWorth = 0;

    int pendingPurchaseDemandCount = 0;

    for (final item in allStockItems) {
      final st =
          (item['status']?.toString() ?? 'AVAILABLE').trim().toUpperCase();
      if (st == 'RESERVED' && item['needsPurchaseVerification'] == true) {
        pendingPurchaseDemandCount++;
        continue;
      }
      if (!_isPhysicalStockUnit(item)) continue;

      final cat =
          (item['productCategory']?.toString() ?? 'MOBILE').toUpperCase();
      final int purchase = (item['purchasePrice'] as num?)?.toInt() ??
          int.tryParse(item['purchasePrice']?.toString() ?? '0') ??
          0;
      final bool isReserved = st == 'RESERVED';

      if (cat == 'ELECTRONICS') {
        if (isReserved) {
          genResCount++;
          genResWorth += purchase;
        } else {
          genAvailCount++;
          genAvailWorth += purchase;
        }
      } else {
        if (isReserved) {
          mobResCount++;
          mobResWorth += purchase;
        } else {
          mobAvailCount++;
          mobAvailWorth += purchase;
        }
      }
    }

    final int totalPhysicalUnits =
        mobAvailCount + mobResCount + genAvailCount + genResCount;
    final int totalAvailableWorth = mobAvailWorth + genAvailWorth;
    final int totalReservedWorth = mobResWorth + genResWorth;
    final int grandPurchaseWorth = totalAvailableWorth + totalReservedWorth;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.goldHighlight, width: 1.8),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryEmerald.withValues(alpha: 0.14),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  AppColors.primaryLight,
                  AppColors.primaryEmerald,
                  AppColors.deepForestEmerald,
                ],
                begin: Alignment.centerRight,
                end: Alignment.centerLeft,
              ),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.goldHighlight, width: 1.3),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.auto_awesome_rounded,
                  size: 21,
                  color: AppColors.goldHighlight,
                ),
                const SizedBox(width: 7),
                const Expanded(
                  child: Text(
                    'موجودہ فزیکل اسٹاک مالیت',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w900,
                      color: AppColors.goldHighlight,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 3.5),
                  decoration: BoxDecoration(
                    color: AppColors.goldHighlight,
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Text(
                    '$totalPhysicalUnits پیسز',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: AppColors.textDark,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          _categoryBreakdownBox(
            iconEmoji: '📱',
            title: 'موبائل اسٹاک',
            availCount: mobAvailCount,
            availWorth: mobAvailWorth,
            reservedCount: mobResCount,
            reservedWorth: mobResWorth,
          ),
          _categoryBreakdownBox(
            iconEmoji: '🧊',
            title: 'جنرل اشیاء',
            availCount: genAvailCount,
            availWorth: genAvailWorth,
            reservedCount: genResCount,
            reservedWorth: genResWorth,
          ),
          if (pendingPurchaseDemandCount > 0)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                'ℹ️ نوٹ: $pendingPurchaseDemandCount آن-ڈیمانڈ / کسٹم آرڈرز کی خریداری ابھی باقی ہے (ان کی رقم خریداری کے بعد شامل ہوگی)۔',
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.pendingOrange,
                ),
              ),
            ),
          const Divider(
            height: 12,
            color: AppColors.borderLight,
            thickness: 1.3,
          ),
          Row(
            children: [
              const Expanded(
                child: Text(
                  '💰 کل فزیکل خرید مالیت (موجود + بُک):',
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textDark,
                  ),
                ),
              ),
              Text(
                'Rs. $grandPurchaseWorth',
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                  color: AppColors.primaryEmerald,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}