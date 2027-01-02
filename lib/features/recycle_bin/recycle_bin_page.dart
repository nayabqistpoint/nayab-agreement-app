import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/box_names.dart';
import 'recycle_bin_controller.dart';

class RecycleBinPage extends StatefulWidget {
  const RecycleBinPage({super.key});

  @override
  State<RecycleBinPage> createState() => _RecycleBinPageState();
}

class _RecycleBinPageState extends State<RecycleBinPage> {
  late final RecycleBinController _controller;

  @override
  void initState() {
    super.initState();
    _controller = RecycleBinController();
    _controller.addListener(() {
      if (mounted) setState(() {});
    });
    _controller.init();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _confirmEmptyBin() {
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text(
            'پورا ری سائیکل بن خالی کریں؟',
            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
          ),
          content: const Text(
            'اس میں موجود تمام حذف شدہ ریکارڈز لوکل اور کلاؤڈ دونوں سے مستقل ختم ہو جائیں گے۔',
            style: TextStyle(fontSize: 13.5),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('منسوخ'),
            ),
            ElevatedButton(
              onPressed: () async {
                final nav = Navigator.of(ctx);
                final messenger = ScaffoldMessenger.of(context);
                final count = await _controller.emptyAll();
                if (ctx.mounted) nav.pop();
                if (!mounted) return;
                messenger.showSnackBar(
                  SnackBar(
                    content: Text('🗑️ $count ریکارڈز مستقل صاف کر دیے گئے!'),
                    backgroundColor: AppColors.errorRed,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.errorRed,
                foregroundColor: Colors.white,
              ),
              child: const Text('ہاں، سب صاف کریں'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(String key, String label, int count) {
    final isSel = _controller.categoryFilter == key;
    return GestureDetector(
      onTap: () => _controller.setFilter(key),
      child: Container(
        margin: const EdgeInsets.only(left: 6),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSel ? AppColors.primaryEmerald : Colors.white,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(
            color: isSel ? AppColors.primaryEmerald : AppColors.borderLight,
          ),
        ),
        child: Text(
          '$label ($count)',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w900,
            color: isSel ? Colors.white : AppColors.textDark,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final list = _controller.items;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.backgroundLight,
        appBar: AppBar(
          title: const Text(
            'ری سائیکل بن (30 دن محفوظ)',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          backgroundColor: AppColors.primaryEmerald,
          foregroundColor: Colors.white,
          actions: [
            if (list.isNotEmpty)
              IconButton(
                icon: const Icon(Icons.delete_forever_rounded),
                tooltip: 'ری سائیکل بن خالی کریں',
                onPressed: _confirmEmptyBin,
              ),
          ],
        ),
        body: Column(
          children: [
            Container(
              width: double.infinity,
              margin: const EdgeInsets.all(10),
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFBEB),
                borderRadius: BorderRadius.circular(9),
                border: Border.all(color: Colors.amber.shade700),
              ),
              child: const Text(
                'ℹ️ حذف شدہ ریکارڈز 30 دن تک یہاں محفوظ رہتے ہیں۔ اس کے بعد خودکار لوکل اور کلاؤڈ سے مستقل صاف ہو جاتے ہیں۔',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF92400E),
                ),
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                children: [
                  _chip('ALL', 'سب', _controller.countFor('ALL')),
                  _chip(BoxNames.stockBox, 'اسٹاک', _controller.countFor(BoxNames.stockBox)),
                  _chip(BoxNames.customerDealsBox, 'معاہدات', _controller.countFor(BoxNames.customerDealsBox)),
                  _chip(BoxNames.customersBox, 'پروفائلز', _controller.countFor(BoxNames.customersBox)),
                  _chip(BoxNames.templatesBox, 'ٹیمپلیٹس', _controller.countFor(BoxNames.templatesBox)),
                  _chip(BoxNames.shopOrdersBox, 'POS آرڈرز', _controller.countFor(BoxNames.shopOrdersBox)),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: list.isEmpty
                  ? const Center(
                      child: Text(
                        'ری سائیکل بن بالکل خالی ہے!',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textMuted,
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      itemCount: list.length,
                      itemBuilder: (context, index) {
                        final item = list[index];
                        final boxName = item['boxName'].toString();
                        final key = item['key'].toString();
                        final daysLeft = (item['daysLeft'] as num?)?.toInt() ?? 30;
                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          color: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(11),
                            side: const BorderSide(color: AppColors.borderLight),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: AppColors.warmTintEmerald,
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                      child: Text(
                                        item['categoryLabel'].toString(),
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w900,
                                          color: AppColors.primaryEmerald,
                                        ),
                                      ),
                                    ),
                                    const Spacer(),
                                    Text(
                                      'باقی $daysLeft دن',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w900,
                                        color: daysLeft <= 5
                                            ? AppColors.errorRed
                                            : AppColors.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  item['title'].toString(),
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.textDark,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  item['subtitle'].toString(),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.black54,
                                  ),
                                ),
                                const Divider(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: ElevatedButton.icon(
                                        onPressed: () => _controller.restore(boxName, key),
                                        icon: const Icon(Icons.restore_rounded, size: 17),
                                        label: const Text('بحال کریں', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w900)),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppColors.primaryEmerald,
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(vertical: 8),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    OutlinedButton.icon(
                                      onPressed: () => _controller.deleteForever(boxName, key),
                                      icon: const Icon(Icons.delete_forever_outlined, size: 17),
                                      label: const Text('مستقل حذف', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w900)),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: AppColors.errorRed,
                                        side: const BorderSide(color: AppColors.errorRed),
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
