import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../tv_remote_controller.dart';

class TvVoiceAndTickerConfigUi extends StatelessWidget {
  final TvRemoteController controller;
  const TvVoiceAndTickerConfigUi({super.key, required this.controller});

  void _showLineDialog(
    BuildContext context, {
    required String dialogTitle,
    required ValueChanged<String> onSave,
    String initialText = '',
  }) {
    final ctrl = TextEditingController(text: initialText);
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Text(dialogTitle,
              style:
                  const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
          content: TextField(
            controller: ctrl,
            autofocus: true,
            maxLines: 3,
            textAlign: TextAlign.right,
            style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.bold),
            decoration: const InputDecoration(
              labelText: 'پیغام / اعلان لکھیں',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('منسوخ'),
            ),
            ElevatedButton(
              onPressed: () {
                onSave(ctrl.text);
                Navigator.pop(ctx);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryEmerald,
                foregroundColor: Colors.white,
              ),
              child: const Text('محفوظ کریں'),
            ),
          ],
        ),
      ),
    );
  }

  void _showVoiceDialog(
    BuildContext context, {
    int? editIndex,
    String initialTag = 'لائیو آفر اعلان',
    String initialTitle = '',
    String initialScript = '',
  }) {
    final tagCtrl = TextEditingController(text: initialTag);
    final titleCtrl = TextEditingController(text: initialTitle);
    final scriptCtrl = TextEditingController(text: initialScript);
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Text(
            editIndex == null ? 'نیا وائس اعلان شامل کریں' : 'وائس اعلان ترمیم کریں',
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: tagCtrl,
                  textAlign: TextAlign.right,
                  decoration: const InputDecoration(
                    labelText: 'بیج لیبل (مثلاً: اسپیشل آفر)',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: titleCtrl,
                  textAlign: TextAlign.right,
                  decoration: const InputDecoration(
                    labelText: 'عنوان (Title)',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: scriptCtrl,
                  maxLines: 4,
                  textAlign: TextAlign.right,
                  decoration: const InputDecoration(
                    labelText: 'مکمل اردو اسکرپٹ (جو TV پر بولا جائے گا)*',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('منسوخ'),
            ),
            ElevatedButton(
              onPressed: () {
                if (editIndex == null) {
                  controller.addVoiceAnnouncement(
                      tagCtrl.text, titleCtrl.text, scriptCtrl.text);
                } else {
                  controller.editVoiceAnnouncement(editIndex, tagCtrl.text,
                      titleCtrl.text, scriptCtrl.text);
                }
                Navigator.pop(ctx);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryEmerald,
                foregroundColor: Colors.white,
              ),
              child: const Text('محفوظ کریں'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSimpleListSection({
    required BuildContext context,
    required String header,
    required IconData icon,
    required List<String> items,
    required VoidCallback onAdd,
    required void Function(int idx, String current) onEdit,
    required ValueChanged<int> onDelete,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.emeraldPillBorder, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.primaryEmerald, size: 20),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '$header (${items.length})',
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textDark,
                  ),
                ),
              ),
              ElevatedButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add, size: 16),
                label: const Text('نیا شامل کریں',
                    style:
                        TextStyle(fontSize: 12, fontWeight: FontWeight.w900)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryEmerald,
                  foregroundColor: Colors.white,
                  visualDensity: VisualDensity.compact,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...List.generate(items.length, (i) {
            return Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.warmTintEmerald,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.emeraldPillBorder),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      items[i],
                      style: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w800),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit_outlined,
                        size: 18, color: AppColors.primaryEmerald),
                    visualDensity: VisualDensity.compact,
                    onPressed: () => onEdit(i, items[i]),
                  ),
                  if (items.length > 1)
                    IconButton(
                      icon: const Icon(Icons.delete_outline,
                          size: 18, color: AppColors.errorRed),
                      visualDensity: VisualDensity.compact,
                      onPressed: () => onDelete(i),
                    ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.cardSurface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.primaryEmerald, width: 1.3),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(Icons.record_voice_over_rounded,
                      color: AppColors.primaryEmerald, size: 21),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '🎙️ بائیں اسٹیج پر چلنے والے وائس اعلانات (${controller.voiceAnnouncements.length}):',
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w900,
                        color: AppColors.primaryEmerald,
                      ),
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _showVoiceDialog(context),
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('نیا اعلان',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w900)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryEmerald,
                      foregroundColor: Colors.white,
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ...List.generate(controller.voiceAnnouncements.length, (i) {
                final v = controller.voiceAnnouncements[i];
                return Container(
                  margin: const EdgeInsets.only(bottom: 7),
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: AppColors.warmSubtleSurface,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.primaryEmerald,
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Text(
                              v['tag'] ?? '',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w900),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              v['title'] ?? '',
                              style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.textDark),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.edit_outlined,
                                size: 18, color: AppColors.primaryEmerald),
                            visualDensity: VisualDensity.compact,
                            onPressed: () => _showVoiceDialog(
                              context,
                              editIndex: i,
                              initialTag: v['tag'] ?? '',
                              initialTitle: v['title'] ?? '',
                              initialScript: v['script'] ?? '',
                            ),
                          ),
                          if (controller.voiceAnnouncements.length > 1)
                            IconButton(
                              icon: const Icon(Icons.delete_outline,
                                  size: 18, color: AppColors.errorRed),
                              visualDensity: VisualDensity.compact,
                              onPressed: () =>
                                  controller.removeVoiceAnnouncement(i),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        v['script'] ?? '',
                        style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.textMuted,
                            fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 10),
        _buildSimpleListSection(
          context: context,
          header: '📢 نیچے چلنے والی نیوز ٹِکر پٹی کے اعلانات',
          icon: Icons.subtitles_rounded,
          items: controller.tickerAnnouncements,
          onAdd: () => _showLineDialog(
            context,
            dialogTitle: 'نیا ٹِکر اعلان شامل کریں',
            onSave: controller.addTickerItem,
          ),
          onEdit: (idx, cur) => _showLineDialog(
            context,
            dialogTitle: 'ٹِکر اعلان ترمیم کریں',
            initialText: cur,
            onSave: (val) => controller.editTickerItem(idx, val),
          ),
          onDelete: controller.removeTickerItem,
        ),
        const SizedBox(height: 10),
        _buildSimpleListSection(
          context: context,
          header: '🛡️ اوپر سبز پٹی کے اعتماد و ڈیل پیغامات',
          icon: Icons.verified_user_outlined,
          items: controller.trustDeals,
          onAdd: () => _showLineDialog(
            context,
            dialogTitle: 'نیا ٹرسٹ پیغام شامل کریں',
            onSave: controller.addTrustDeal,
          ),
          onEdit: (idx, cur) => _showLineDialog(
            context,
            dialogTitle: 'ٹرسٹ پیغام ترمیم کریں',
            initialText: cur,
            onSave: (val) => controller.editTrustDeal(idx, val),
          ),
          onDelete: controller.removeTrustDeal,
        ),
      ],
    );
  }
}