import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../core/constants/box_names.dart';
import '../../../core/database/hive_box_manager.dart';
import '../../../sync/push/templates_push_service.dart';

class TemplateSyncStatusBadge extends StatefulWidget {
  const TemplateSyncStatusBadge({super.key});

  @override
  State<TemplateSyncStatusBadge> createState() => _TemplateSyncStatusBadgeState();
}

class _TemplateSyncStatusBadgeState extends State<TemplateSyncStatusBadge> {
  bool _syncing = false;

  Future<void> _showStatusDialogAndSync() async {
    final box = HiveBoxManager.getBox(BoxNames.templatesBox);
    final items = [];
    for (final key in box.keys) {
      final raw = box.get(key);
      if (raw is Map && raw['isDeleted'] != true) {
        final name = (raw['title'] ?? raw['name'] ?? raw['templateName'] ?? key).toString();
        final isSynced = raw['isSynced'] == true;
        final pdfUrl = (raw['pdfUrl'] ?? '').toString();
        final hasUrl = pdfUrl.startsWith('http');
        items.add({
          'name': name,
          'isSynced': isSynced,
          'hasUrl': hasUrl,
        });
      }
    }

    if (!mounted) return;
    await showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          title: const Row(
            children: [
              Icon(Icons.cloud_done, color: Color(0xFF0A4D3C)),
              SizedBox(width: 8),
              Text('ٹیمپلیٹس سنک اسٹیٹس', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          ),
          content: SizedBox(
            width: 340,
            child: items.isEmpty
                ? const Text('ابھی کوئی فعال ٹیمپلیٹ موجود نہیں ہے۔')
                : ListView.separated(
                    shrinkWrap: true,
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (_, i) {
                      final it = items[i];
                      final ok = it['isSynced'] == true;
                      return ListTile(
                        dense: true,
                        leading: Icon(
                          ok ? Icons.check_circle : Icons.cancel,
                          color: ok ? Colors.green : Colors.red,
                        ),
                        title: Text(
                          it['name'].toString(),
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: ok ? Colors.black87 : Colors.red.shade800,
                          ),
                        ),
                        subtitle: Text(
                          ok
                              ? 'فائر اسٹور اور کلاؤڈنری پر محفوظ'
                              : (it['hasUrl'] == true
                                  ? 'فائر اسٹور سنک باقی ہے'
                                  : 'کلاؤڈنری لنک باقی ہے (نیٹ چیک کریں)'),
                          style: TextStyle(fontSize: 11, color: ok ? Colors.green.shade700 : Colors.red),
                        ),
                      );
                    },
                  ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('بند کریں'),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0A4D3C)),
              onPressed: () async {
                Navigator.pop(ctx);
                if (_syncing) return;
                setState(() => _syncing = true);
                await TemplatesPushService.pushUnsynced();
                if (mounted) setState(() => _syncing = false);
              },
              icon: const Icon(Icons.sync, size: 18, color: Colors.white),
              label: const Text('ابھی سنک کریں', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final box = HiveBoxManager.getBox(BoxNames.templatesBox);
    return ValueListenableBuilder(
      valueListenable: box.listenable(),
      builder: (context, Box b, _) {
        int pendingCount = 0;
        for (final key in b.keys) {
          final raw = b.get(key);
          if (raw is Map && raw['isDeleted'] != true && raw['isSynced'] == false) {
            pendingCount++;
          }
        }
        final allSynced = pendingCount == 0;

        if (_syncing) {
          return const Padding(
            padding: EdgeInsets.symmetric(horizontal: 10),
            child: Center(
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              ),
            ),
          );
        }

        return Tooltip(
          message: allSynced
              ? 'تمام فعال ٹیمپلیٹس سنک ہیں (تفصیل دیکھیں)'
              : '$pendingCount ٹیمپلیٹ باقی ہیں (تفصیل دیکھیں)',
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: _showStatusDialogAndSync,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    allSynced ? Icons.check_circle : Icons.cancel,
                    color: allSynced ? Colors.greenAccent : Colors.redAccent,
                    size: 22,
                  ),
                  if (!allSynced) ...[
                    const SizedBox(width: 4),
                    Text(
                      '$pendingCount',
                      style: const TextStyle(
                        color: Colors.redAccent,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
