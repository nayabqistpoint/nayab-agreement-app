import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/box_names.dart';
import '../../../core/database/hive_box_manager.dart';
import '../../../core/models/tag_bank_item_model.dart';
import '../../../core/services/tags_bank_service.dart';
import '../../../core/time/time_status_service.dart';

class StampTagsToolbarUi extends StatelessWidget {
  final String? activePendingTag;
  final bool isPendingStatic;
  final VoidCallback onSelectStaticToStamp;
  final VoidCallback onSelectEmptyTagToStamp;
  final Function(String) onSelectTagToStamp;
  final Function(String) onInsertTagInText;

  const StampTagsToolbarUi({
    super.key,
    this.activePendingTag,
    this.isPendingStatic = false,
    required this.onSelectStaticToStamp,
    required this.onSelectEmptyTagToStamp,
    required this.onSelectTagToStamp,
    required this.onInsertTagInText,
  });

  void _showAddCustomTagDialog(BuildContext context) {
    final textCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text(
            'نیا کسٹم / واٹس ایپ ٹیگ بنائیں',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          content: TextField(
            controller: textCtrl,
            autofocus: true,
            textAlign: TextAlign.right,
            decoration: const InputDecoration(
              hintText: 'مثلاً: گواہ کا نام، بقایا رقم، قومیت',
              border: OutlineInputBorder(),
              isDense: true,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('منسوخ'),
            ),
            ElevatedButton(
              onPressed: () async {
                final clean = textCtrl.text
                    .replaceAll('{{', '')
                    .replaceAll('}}', '')
                    .trim();
                if (clean.isNotEmpty) {
                  final id = 'cst_${DateTime.now().millisecondsSinceEpoch}';
                  await TagsBankService.saveTagItem(
                    TagBankItemModel(
                      id: id,
                      urduName: clean,
                      source: TagSourceType.custom,
                      isEnabled: true,
                      isSynced: false,
                      updatedAt: TimeStatusService.nowUtcIso(),
                    ),
                  );
                  if (ctx.mounted) Navigator.pop(ctx);
                  onSelectTagToStamp(clean);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryEmerald,
                foregroundColor: Colors.white,
              ),
              child: const Text('محفوظ کریں اور لگائیں'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteCustomTag(TagBankItemModel item) async {
    await TagsBankService.saveTagItem(
      TagBankItemModel(
        id: item.id,
        urduName: item.urduName,
        source: item.source,
        rawKey: item.rawKey,
        isEnabled: false,
        valueTranslations: item.valueTranslations,
        isSynced: false,
        updatedAt: TimeStatusService.nowUtcIso(),
        isDeleted: true,
      ),
    );
  }

  Widget _buildTagChip(TagBankItemModel item, int index) {
    final String tag = item.urduName;
    final bool isSelected = activePendingTag == tag;
    final bool isPos = item.source == TagSourceType.pos;

    final Color baseColor =
        isPos ? Colors.blue.shade800 : AppColors.primaryEmerald;
    final Color bgColor = isSelected
        ? baseColor.withAlpha(45)
        : (isPos ? Colors.blue.shade50 : const Color(0xFFF0FDF4));
    final Color borderColor = isSelected
        ? baseColor
        : (isPos ? Colors.blue.shade300 : const Color(0xFF86EFAC));

    return ReorderableDelayedDragStartListener(
      key: ValueKey(item.id),
      index: index,
      child: Container(
        margin: const EdgeInsets.only(left: 6),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: borderColor,
            width: isSelected ? 1.8 : 1.1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ReorderableDragStartListener(
              index: index,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Icon(
                  Icons.drag_indicator,
                  size: 15,
                  color: isPos ? Colors.blue.shade400 : const Color(0xFF94A3B8),
                ),
              ),
            ),
            const SizedBox(width: 2),
            Icon(
              isPos ? Icons.point_of_sale_rounded : Icons.label_outline,
              size: 13,
              color: baseColor,
            ),
            const SizedBox(width: 3),
            InkWell(
              onTap: () => onSelectTagToStamp(tag),
              onDoubleTap: () => onInsertTagInText(tag),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Text(
                  tag,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: baseColor,
                  ),
                ),
              ),
            ),
            if (!isPos) ...[
              const SizedBox(width: 3),
              InkWell(
                onTap: () => _deleteCustomTag(item),
                child: Padding(
                  padding: const EdgeInsets.all(2.0),
                  child:
                      Icon(Icons.close, size: 13, color: Colors.red.shade600),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade300, width: 1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ElevatedButton.icon(
                  onPressed: onSelectStaticToStamp,
                  icon: const Icon(Icons.text_fields, size: 13.5),
                  label: Text(
                    isPendingStatic ? 'تحریر (کلک کریں)' : 'تحریر لکھیں',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isPendingStatic
                        ? Colors.orange.shade800
                        : Colors.teal.shade700,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    minimumSize: const Size(0, 30),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                ElevatedButton.icon(
                  onPressed: onSelectEmptyTagToStamp,
                  icon: const Icon(Icons.data_object, size: 13.5),
                  label: Text(
                    activePendingTag == '__empty_tag__'
                        ? 'خالی ٹیگ (کلک کریں)'
                        : 'خالی ٹیگ {{ }}',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: activePendingTag == '__empty_tag__'
                        ? Colors.orange.shade800
                        : Colors.indigo.shade700,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    minimumSize: const Size(0, 30),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                ElevatedButton.icon(
                  onPressed: () => _showAddCustomTagDialog(context),
                  icon: const Icon(Icons.add, size: 13.5),
                  label: const Text(
                    'نیا ٹیگ',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryEmerald,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    minimumSize: const Size(0, 30),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                InkWell(
                  onTap: () => onSelectTagToStamp('تاریخِ تحریر'),
                  onDoubleTap: () => onInsertTagInText('تاریخِ تحریر'),
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    height: 30,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: activePendingTag == 'تاریخِ تحریر'
                          ? Colors.orange.shade800
                          : const Color(0xFF9F1239),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: AppColors.goldHighlight,
                        width: 1.2,
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.calendar_today_rounded,
                          size: 12.5,
                          color: AppColors.goldHighlight,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'تاریخِ تحریر',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          ValueListenableBuilder(
            valueListenable: HiveBoxManager.listenToBox(BoxNames.tagsBox),
            builder: (context, box, _) {
              final allTags = TagsBankService.getAllActiveTags();
              return SizedBox(
                height: 36,
                child: ReorderableListView(
                  scrollDirection: Axis.horizontal,
                  buildDefaultDragHandles: false,
                  onReorderItem: (int oldIndex, int newIndex) async {
                    final updatedList = List<TagBankItemModel>.from(allTags);
                    final item = updatedList.removeAt(oldIndex);
                    updatedList.insert(newIndex, item);
                    await TagsBankService.saveReorderedTags(updatedList);
                  },
                  children: [
                    for (int i = 0; i < allTags.length; i++)
                      _buildTagChip(allTags[i], i),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}