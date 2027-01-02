import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/box_names.dart';
import '../../core/database/hive_box_manager.dart';
import 'args/customer_detail_args.dart';
import 'components/customer_deal_card_ui.dart';
import 'components/customer_detail_header_ui.dart';
import 'customer_detail_controller.dart';

class CustomerDetailPage extends StatefulWidget {
  final CustomerDetailArgs args;
  const CustomerDetailPage({super.key, required this.args});

  @override
  State<CustomerDetailPage> createState() => _CustomerDetailPageState();
}

class _CustomerDetailPageState extends State<CustomerDetailPage> {
  late final CustomerDetailController _controller;

  @override
  void initState() {
    super.initState();
    _controller = CustomerDetailController(widget.args);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _confirmDeleteProfile() {
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text(
            'مکمل ریکارڈ حذف کریں؟',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          content: const Text(
            'کیا آپ واقعی اس فرد اور اس کے تمام منسلک معاہدات کو ہمیشہ کے لیے حذف کرنا چاہتے ہیں؟',
            style: TextStyle(fontSize: 13.5),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('منسوخ'),
            ),
            ElevatedButton(
              onPressed: () async {
                final dialogNav = Navigator.of(ctx);
                final pageNav = Navigator.of(context);
                await _controller.deleteEntireProfile();
                if (ctx.mounted) dialogNav.pop();
                if (mounted) pageNav.pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade700,
                foregroundColor: Colors.white,
              ),
              child: const Text('ہاں، حذف کریں'),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDeleteDeal(String dealId) {
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text(
            'معاہدہ حذف کریں؟',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          content: const Text(
            'کیا آپ واقعی یہ معاہدہ حذف کرنا چاہتے ہیں؟',
            style: TextStyle(fontSize: 13.5),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('منسوخ'),
            ),
            ElevatedButton(
              onPressed: () async {
                final dialogNav = Navigator.of(ctx);
                await _controller.deleteSingleDeal(dealId);
                if (ctx.mounted) dialogNav.pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade700,
                foregroundColor: Colors.white,
              ),
              child: const Text('حذف کریں'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSupplierStockCard(Map<String, dynamic> item) {
    final id = item['id']?.toString() ?? '';
    final name = item['itemName']?.toString() ?? 'موبائل / آئٹم';
    final imei = (item['imeiNo']?.toString() ?? '').isNotEmpty
        ? item['imeiNo'].toString()
        : (item['serialNo']?.toString() ?? '');
    final purchase = item['purchasePrice']?.toString() ?? '0';
    final sale = item['salePrice']?.toString() ?? '0';
    final status = (item['status']?.toString() ?? 'AVAILABLE').toUpperCase();
    final soldToName = item['soldToName']?.toString() ?? '';
    final soldToCnic = item['soldToCnic']?.toString() ?? '';
    final soldPlan = item['soldPlanSummary']?.toString() ?? '';
    final reservedInfo = item['reservedCustomerInfo']?.toString() ?? '';

    Color badgeBg = Colors.green.shade100;
    Color badgeText = Colors.green.shade900;
    String statusText = 'اسٹاک میں موجود';
    if (status == 'SOLD') {
      badgeBg = Colors.indigo.shade100;
      badgeText = Colors.indigo.shade900;
      statusText = 'فروخت شدہ';
    } else if (status == 'RESERVED') {
      badgeBg = Colors.orange.shade100;
      badgeText = Colors.orange.shade900;
      statusText = 'بُک شدہ';
    } else if (status == 'ON_ORDER') {
      badgeBg = Colors.teal.shade100;
      badgeText = Colors.teal.shade900;
      statusText = 'آرڈر پر دستیاب';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: status == 'SOLD' ? Colors.indigo.shade200 : AppColors.borderLight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '$name ($id)',
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textDark,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  statusText,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w900,
                    color: badgeText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'IMEI / سیریل: ${imei.isNotEmpty ? imei : "درج نہیں"}  •  خرید: Rs. $purchase  •  فروخت: Rs. $sale',
            style: const TextStyle(fontSize: 12.5, color: Colors.black87),
          ),
          if (status == 'SOLD' && soldToName.isNotEmpty) ...[
            const Divider(height: 12),
            Text(
              'فروخت برائے: $soldToName ${soldToCnic.isNotEmpty ? "($soldToCnic)" : ""}',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w900,
                color: Colors.indigo.shade900,
              ),
            ),
            if (soldPlan.isNotEmpty)
              Text(
                soldPlan,
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
          ] else if (status == 'RESERVED' && reservedInfo.isNotEmpty) ...[
            const Divider(height: 12),
            Text(
              'بُک شدہ کسٹمر: $reservedInfo',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w900,
                color: Colors.orange.shade900,
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.backgroundLight,
        appBar: AppBar(
          title: const Text(
            'مکمل پروفائل و ٹریک ریکارڈ',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          backgroundColor: AppColors.primaryEmerald,
          foregroundColor: Colors.white,
          actions: [
            IconButton(
              icon: const Icon(Icons.delete_forever_outlined),
              tooltip: 'مکمل پروفائل حذف کریں',
              onPressed: _confirmDeleteProfile,
            ),
          ],
        ),
        body: ValueListenableBuilder(
          valueListenable: HiveBoxManager.listenToBox(BoxNames.customersBox),
          builder: (context, custBox, child) {
            final customer = _controller.profile;
            if (customer == null) {
              return const Center(
                child: Text(
                  'یہ ریکارڈ دستیاب نہیں ہے یا حذف کر دیا گیا ہے۔',
                  style: TextStyle(color: AppColors.textMuted),
                ),
              );
            }
            if (_controller.isSupplierProfile) {
              return ValueListenableBuilder(
                valueListenable: HiveBoxManager.listenToBox(BoxNames.stockBox),
                builder: (context, stockBox, _) {
                  final items = _controller.supplierStockItems;
                  final avail = items.where((i) => (i['status']?.toString() ?? 'AVAILABLE').toUpperCase() == 'AVAILABLE').length;
                  final sold = items.where((i) => (i['status']?.toString() ?? '').toUpperCase() == 'SOLD').length;
                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        CustomerDetailHeaderUi(customer: customer),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            const Icon(Icons.inventory_2_outlined, size: 19, color: AppColors.primaryEmerald),
                            const SizedBox(width: 6),
                            Text(
                              'سپلائر اسٹاک ٹریک ریکارڈ (کل: ${items.length} | موجود: $avail | فروخت شدہ: $sold)',
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 14.5,
                                color: AppColors.textDark,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        if (items.isEmpty)
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Text(
                              'اس سپلائر کے نام سے ابھی تک کوئی اسٹاک درج نہیں ملا۔',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.black54),
                            ),
                          )
                        else
                          ...items.map(_buildSupplierStockCard),
                      ],
                    ),
                  );
                },
              );
            }
            return ValueListenableBuilder(
              valueListenable: HiveBoxManager.listenToBox(BoxNames.customerDealsBox),
              builder: (context, dealsBox, child) {
                final deals = _controller.deals;
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      CustomerDetailHeaderUi(customer: customer),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          const Icon(Icons.receipt_long_outlined,
                              size: 18, color: AppColors.primaryEmerald),
                          const SizedBox(width: 6),
                          Text(
                            'تمام منسلک معاہدات (بطور خریدار یا ضامن: ${deals.length})',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (deals.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(28),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            children: [
                              Icon(Icons.folder_open_outlined,
                                  size: 45, color: Colors.grey.shade400),
                              const SizedBox(height: 8),
                              const Text(
                                'اس فرد کے نام پر کوئی معاہدہ درج نہیں ہے',
                                style: TextStyle(color: Colors.black54),
                              ),
                            ],
                          ),
                        )
                      else
                        ...deals.map(
                          (deal) => CustomerDealCardUi(
                            deal: deal,
                            viewingProfileCnic: customer.cnic,
                            onLoadIntoBucket: () async {
                              final nav = Navigator.of(context);
                              await _controller.loadDealToCounter(deal);
                              if (!mounted) return;
                              nav.popUntil((route) => route.isFirst);
                            },
                            onGenerateNotice: () async {
                              final nav = Navigator.of(context);
                              await _controller.prepareNoticeToCounter(deal);
                              if (!mounted) return;
                              nav.popUntil((route) => route.isFirst);
                            },
                            onDeleteDeal: () => _confirmDeleteDeal(deal.id),
                          ),
                        ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
