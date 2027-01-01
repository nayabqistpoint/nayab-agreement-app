import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/models/document_template_model.dart';

class CounterBundleSelectorUi extends StatelessWidget {
  final List<String> availableTemplates;
  final List<String> selectedTemplates;
  final Map<String, DocumentTemplateModel> templateModelsMap;
  final Map<String, bool> templateHasCustomStamp;
  final Function(String title) onToggleTemplate;
  final VoidCallback onSelectAll;
  final VoidCallback onClearAll;
  final Function(String title) onOpenSingleEditor;
  final Function(String title) onDeleteTemplate;
  final Function(String title) onAttachStampToTemplate;
  final VoidCallback? onOpenBucket;
  final void Function(int oldIndex, int newIndex)? onReorderIndex;
  final int filledFieldsCount;
  final int totalFieldsCount;

  const CounterBundleSelectorUi({
    super.key,
    required this.availableTemplates,
    required this.selectedTemplates,
    required this.templateModelsMap,
    required this.templateHasCustomStamp,
    required this.onToggleTemplate,
    required this.onSelectAll,
    required this.onClearAll,
    required this.onOpenSingleEditor,
    required this.onDeleteTemplate,
    required this.onAttachStampToTemplate,
    this.onOpenBucket,
    this.onReorderIndex,
    this.filledFieldsCount = 0,
    this.totalFieldsCount = 0,
  });

  void _showDeleteConfirmation(BuildContext context, String title) {
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.red, size: 24),
              SizedBox(width: 8),
              Text(
                'ٹیمپلیٹ ڈیلیٹ کریں؟',
                style: TextStyle(fontFamily: 'JameelNoori', fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: Text(
            'کیا آپ واقعی "$title" کو ہمیشہ کے لیے ڈیلیٹ کرنا چاہتے ہیں؟\nیہ عمل واپس نہیں لایا جا سکے گا۔',
            style: const TextStyle(fontFamily: 'JameelNoori', fontSize: 15),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('منسوخ کریں', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                onDeleteTemplate(title);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade700,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
              ),
              child: const Text('ہاں، ڈیلیٹ کریں'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isAllSelected = availableTemplates.isNotEmpty &&
        selectedTemplates.length == availableTemplates.length;
    final int missingCount =
        totalFieldsCount > filledFieldsCount ? (totalFieldsCount - filledFieldsCount) : 0;
    final bool isReady = totalFieldsCount > 0 && missingCount == 0;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              InkWell(
                onTap: isAllSelected ? onClearAll : onSelectAll,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isAllSelected
                        ? AppColors.primaryEmerald.withAlpha(24)
                        : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isAllSelected
                          ? AppColors.primaryEmerald
                          : const Color(0xFF94A3B8),
                      width: 1.4,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isAllSelected
                            ? Icons.check_box_rounded
                            : Icons.check_box_outline_blank_rounded,
                        size: 23,
                        color: isAllSelected
                            ? AppColors.primaryEmerald
                            : AppColors.textMuted,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        isAllSelected ? 'سب ختم' : 'سب چنیں',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          color: isAllSelected
                              ? AppColors.primaryEmerald
                              : AppColors.textDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (onOpenBucket != null)
                Expanded(
                  child: InkWell(
                    onTap: onOpenBucket,
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: isReady
                            ? const Color(0xFFECFDF5)
                            : const Color(0xFFFEF2F2),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isReady
                              ? AppColors.successGreen
                              : AppColors.errorRed,
                          width: 1.2,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            isReady
                                ? Icons.check_circle_rounded
                                : Icons.assignment_late_rounded,
                            size: 17,
                            color: isReady
                                ? AppColors.successGreen
                                : AppColors.errorRed,
                          ),
                          const SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              isReady
                                  ? 'ڈیٹا بالٹی و میپر (✓ مکمل)'
                                  : 'ڈیٹا بالٹی و میپر ($missingCount باقی)',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w900,
                                color: isReady
                                    ? AppColors.successGreen
                                    : AppColors.errorRed,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 36,
            child: ReorderableListView.builder(
              scrollDirection: Axis.horizontal,
              buildDefaultDragHandles: false,
              itemCount: availableTemplates.length,
              onReorderItem: (oldIndex, newIndex) {
                onReorderIndex?.call(oldIndex, newIndex);
              },
              itemBuilder: (context, index) {
                final t = availableTemplates[index];
                final isSelected = selectedTemplates.contains(t);
                final doc = templateModelsMap[t];
                final bool isStampOverlay = doc?.mode == DocumentMode.stampOverlay;
                final bool hasCustomStamp = templateHasCustomStamp[t] ?? false;

                return ReorderableDelayedDragStartListener(
                  key: ValueKey('tpl_$t'),
                  index: index,
                  child: MouseRegion(
                    cursor: SystemMouseCursors.grab,
                    child: Container(
                      margin: const EdgeInsets.only(left: 7.0),
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primaryEmerald.withAlpha(20)
                            : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primaryEmerald
                              : const Color(0xFFCBD5E1),
                          width: isSelected ? 1.5 : 1.0,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          InkWell(
                            onTap: () => onToggleTemplate(t),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  isSelected
                                      ? Icons.check_box_rounded
                                      : Icons.check_box_outline_blank_rounded,
                                  size: 19,
                                  color: isSelected
                                      ? AppColors.primaryEmerald
                                      : Colors.black45,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  t,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight:
                                        isSelected ? FontWeight.bold : FontWeight.w600,
                                    color: isSelected
                                        ? AppColors.primaryEmerald
                                        : const Color(0xFF1E293B),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (isStampOverlay) ...[
                            const SizedBox(width: 5),
                            InkWell(
                              onTap: () => onAttachStampToTemplate(t),
                              borderRadius: BorderRadius.circular(4),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 5, vertical: 2),
                                decoration: BoxDecoration(
                                  color: hasCustomStamp
                                      ? AppColors.successGreen
                                      : Colors.brown.shade700,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.picture_as_pdf,
                                        size: 11, color: Colors.white),
                                    const SizedBox(width: 2),
                                    Text(
                                      hasCustomStamp ? '✓' : '+',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(width: 5),
                          Container(height: 14, width: 1, color: Colors.black26),
                          const SizedBox(width: 3),
                          InkWell(
                            onTap: () => onOpenSingleEditor(t),
                            borderRadius: BorderRadius.circular(4),
                            child: const Padding(
                              padding: EdgeInsets.all(2.0),
                              child: Icon(Icons.edit_note,
                                  size: 18, color: AppColors.primaryEmerald),
                            ),
                          ),
                          InkWell(
                            onTap: () => _showDeleteConfirmation(context, t),
                            borderRadius: BorderRadius.circular(4),
                            child: Padding(
                              padding: const EdgeInsets.all(2.0),
                              child: Icon(Icons.close,
                                  size: 15, color: Colors.red.shade600),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}