import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/box_names.dart';
import '../../../core/database/hive_box_manager.dart';
import '../../../core/widgets/portable_image_ui.dart';
import '../pos_remote_controller.dart';
import '../services/pos_remote_config_service.dart';

class StoreBrandingConfigUi extends StatefulWidget {
  final PosRemoteController controller;
  const StoreBrandingConfigUi({super.key, required this.controller});
  @override
  State<StoreBrandingConfigUi> createState() => _StoreBrandingConfigUiState();
}

class _StoreBrandingConfigUiState extends State<StoreBrandingConfigUi> {
  bool _isGroupingExpanded = false;
  bool _isUspCardExpanded = false;
  bool _isCardRibbonExpanded = false;
  bool _isConditionsExpanded = false;
  int _groupingCategoryTab = 0;

  Future<void> _pickImage(
    ImageSource source,
    ValueChanged<String> onPicked,
  ) async {
    try {
      final picker = ImagePicker();
      final XFile? file = await picker.pickImage(
        source: source,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 85,
      );
      if (file == null) return;
      if (kIsWeb) {
        final bytes = await file.readAsBytes();
        onPicked('data:image/jpeg;base64,${base64Encode(bytes)}');
      } else {
        onPicked(file.path);
      }
    } catch (_) {}
  }

  Widget _imagePickerCard({
    required String title,
    required String subtitle,
    required String currentUrl,
    required bool isVisible,
    required ValueChanged<bool> onToggleVisible,
    required ValueChanged<String> onUrlChanged,
    required VoidCallback onClear,
    required IconData fallbackIcon,
    required bool isPassport,
  }) {
    final hasImg = currentUrl.trim().isNotEmpty && currentUrl != 'null';
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFCBD5E1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(isPassport ? 8 : 10),
                child: Container(
                  width: isPassport ? 50 : 54,
                  height: isPassport ? 58 : 54,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDF4),
                    border: Border.all(
                      color: AppColors.primaryEmerald,
                      width: 1.3,
                    ),
                    borderRadius: BorderRadius.circular(isPassport ? 8 : 10),
                  ),
                  child: PortableImageUi(
                    pathOrUrl: currentUrl,
                    fit: BoxFit.cover,
                    fallbackIcon: fallbackIcon,
                    fallbackIconSize: 26,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13.5,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 5,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () =>
                              _pickImage(ImageSource.gallery, onUrlChanged),
                          icon: const Icon(Icons.photo_library_outlined,
                              size: 14),
                          label: const Text('گیلری',
                              style: TextStyle(fontSize: 11.5)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryEmerald,
                            foregroundColor: Colors.white,
                            visualDensity: VisualDensity.compact,
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: () =>
                              _pickImage(ImageSource.camera, onUrlChanged),
                          icon: const Icon(Icons.camera_alt_outlined, size: 14),
                          label: const Text('کیمرہ',
                              style: TextStyle(fontSize: 11.5)),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primaryEmerald,
                            visualDensity: VisualDensity.compact,
                          ),
                        ),
                        if (hasImg)
                          IconButton(
                            icon: const Icon(Icons.delete_outline,
                                size: 18, color: AppColors.errorRed),
                            tooltip: 'تصویر ہٹائیں',
                            visualDensity: VisualDensity.compact,
                            onPressed: onClear,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            visualDensity: VisualDensity.compact,
            title: const Text(
              'POS اسکرین پر یہ تصویر دکھائیں',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5),
            ),
            value: isVisible,
            activeTrackColor: AppColors.primaryEmerald,
            onChanged: onToggleVisible,
          ),
        ],
      ),
    );
  }

  Widget _buildRuleSelectorRow({
    required String label,
    required String currentType,
    required String noneOrStrictValue,
    required List<DropdownMenuItem<String>> items,
    required ValueChanged<String> onTypeChanged,
    required TextEditingController valController,
  }) {
    final bool showInput = currentType != noneOrStrictValue;
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: DropdownButtonFormField<String>(
            key: ValueKey('${label}_$currentType'),
            initialValue: currentType,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: label,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 9, vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              filled: true,
              fillColor: Colors.white,
              isDense: true,
            ),
            items: items,
            onChanged: (v) {
              if (v != null) onTypeChanged(v);
            },
          ),
        ),
        if (showInput) ...[
          const SizedBox(width: 5),
          Expanded(
            flex: 2,
            child: TextField(
              controller: valController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              textAlign: TextAlign.left,
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 15,
              ),
              decoration: InputDecoration(
                labelText: currentType == 'PERCENT' ? 'شرح (%)' : 'رقم (Rs)',
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                filled: true,
                fillColor: Colors.white,
                isDense: true,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildCashSaleControlCard() {
    final c = widget.controller;
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: c.cashSaleEnabled
              ? AppColors.primaryEmerald
              : const Color(0xFF94A3B8),
          width: 1.3,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            title: const Text(
              '💵 نقد فروخت (Direct Cash Sale) سہولت آن رکھیں',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 14,
                color: AppColors.textDark,
              ),
            ),
            subtitle: const Text(
              'بند کرنے پر POS ایپ میں نقد فروخت کا بٹن مکمل غائب ہو جائے گا',
              style: TextStyle(fontSize: 11, color: AppColors.textMuted),
            ),
            value: c.cashSaleEnabled,
            activeTrackColor: AppColors.primaryEmerald,
            onChanged: c.setCashSaleEnabled,
          ),
          if (c.cashSaleEnabled) ...[
            const Divider(height: 10),
            _buildRuleSelectorRow(
              label: 'ابتدائی نقد قیمت (Default Markup)',
              currentType: c.cashMarkupType,
              noneOrStrictValue: 'NONE',
              valController: c.cashMarkupValCtrl,
              onTypeChanged: c.setCashMarkupType,
              items: const [
                DropdownMenuItem(
                  value: 'NONE',
                  child: Text('کوئی اضافہ نہیں (Base Price)'),
                ),
                DropdownMenuItem(
                  value: 'PERCENT',
                  child: Text('فیصد (%) اضافہ'),
                ),
                DropdownMenuItem(
                  value: 'FIXED',
                  child: Text('فکس روپے (Rs) اضافہ'),
                ),
              ],
            ),
            const SizedBox(height: 4),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              visualDensity: VisualDensity.compact,
              title: const Text(
                'سیلز مین کو POS ایپ پر نقد قیمت کم/زیادہ کرنے کی اجازت دیں',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5),
              ),
              value: c.allowCashPriceEdit,
              activeTrackColor: AppColors.primaryEmerald,
              onChanged: c.setAllowCashPriceEdit,
            ),
            if (c.allowCashPriceEdit) ...[
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Colors.amber.shade700,
                    width: 1.1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.gpp_good_rounded,
                          size: 17,
                          color: Colors.amber.shade900,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            'سیلز مین پرائس بیریئر (کم از کم اور زیادہ سے زیادہ حد):',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 12.5,
                              color: Colors.amber.shade900,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _buildRuleSelectorRow(
                      label: 'نیچے کا بیریئر (زیادہ سے زیادہ رعایت / Floor)',
                      currentType: c.cashMinFloorType,
                      noneOrStrictValue: 'BASE_STRICT',
                      valController: c.cashMinFloorValCtrl,
                      onTypeChanged: c.setCashMinFloorType,
                      items: const [
                        DropdownMenuItem(
                          value: 'BASE_STRICT',
                          child: Text('بیس پرائس سے کم نہیں (Strict Base)'),
                        ),
                        DropdownMenuItem(
                          value: 'PERCENT',
                          child: Text('بیس سے زیادہ سے زیادہ (%) رعایت'),
                        ),
                        DropdownMenuItem(
                          value: 'FIXED',
                          child: Text('بیس سے زیادہ سے زیادہ (Rs) رعایت'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _buildRuleSelectorRow(
                      label: 'اوپر کا بیریئر (زیادہ سے زیادہ حد / Ceiling)',
                      currentType: c.cashMaxCeilingType,
                      noneOrStrictValue: 'NONE',
                      valController: c.cashMaxCeilingValCtrl,
                      onTypeChanged: c.setCashMaxCeilingType,
                      items: const [
                        DropdownMenuItem(
                          value: 'NONE',
                          child: Text('کوئی اوپری حد نہیں (Unlimited)'),
                        ),
                        DropdownMenuItem(
                          value: 'PERCENT',
                          child: Text('بیس سے زیادہ سے زیادہ (%) اوپر'),
                        ),
                        DropdownMenuItem(
                          value: 'FIXED',
                          child: Text('بیس سے زیادہ سے زیادہ (Rs) اوپر'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  String _buildLiveSummary(FieldDefList allOptions, List<String> activeKeys) {
    final labelMap = {
      for (final o in allOptions) o['key']!: o['urduLabel']!.split(' (').first,
    };
    final List<String> activeLabels = [];
    for (final k in activeKeys) {
      final lbl = labelMap[k];
      if (lbl != null && lbl.isNotEmpty) {
        activeLabels.add(lbl);
      }
    }
    return activeLabels.isEmpty ? 'صرف کیٹگری' : activeLabels.join(' + ');
  }

  Widget _buildCategoryTabBtn(int idx, String label, IconData icon) {
    final isSel = _groupingCategoryTab == idx;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _groupingCategoryTab = idx),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 5),
          decoration: BoxDecoration(
            color: isSel ? AppColors.primaryEmerald : Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSel
                  ? AppColors.primaryEmerald
                  : AppColors.emeraldPillBorder,
              width: 1.2,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 15,
                color: isSel ? Colors.white : AppColors.primaryEmerald,
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: isSel ? Colors.white : AppColors.textDark,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _onToggleAndAutoSync({
    required bool isMobile,
    required String key,
    required bool selected,
  }) async {
    widget.controller.toggleCategoryGroupingKey(
      isMobile: isMobile,
      key: key,
      selected: selected,
    );
    await PosRemoteConfigService.saveFullConfig({
      'mobileGroupingMatchKeys':
          List<String>.from(widget.controller.mobileGroupingMatchKeys),
      'generalGroupingMatchKeys':
          List<String>.from(widget.controller.generalGroupingMatchKeys),
    });
  }

  Widget _buildCollapsibleGroupingCard() {
    return ValueListenableBuilder(
      valueListenable: HiveBoxManager.listenToBox(BoxNames.appConfigBox),
      builder: (context, _, _) {
        final bool isMobTab = _groupingCategoryTab == 0;
        final mobOptions =
            PosRemoteConfigService.getGroupingOptionsForCategory(isMobile: true);
        final genOptions =
            PosRemoteConfigService.getGroupingOptionsForCategory(isMobile: false);
        final currentOptions = isMobTab ? mobOptions : genOptions;
        final currentKeys = isMobTab
            ? widget.controller.mobileGroupingMatchKeys
            : widget.controller.generalGroupingMatchKeys;
        final mobSummary = _buildLiveSummary(
            mobOptions, widget.controller.mobileGroupingMatchKeys);
        final genSummary = _buildLiveSummary(
            genOptions, widget.controller.generalGroupingMatchKeys);
        return Container(
          decoration: BoxDecoration(
            color: AppColors.warmTintEmerald,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: AppColors.primaryEmerald,
              width: _isGroupingExpanded ? 1.5 : 1.2,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              InkWell(
                onTap: () => setState(
                    () => _isGroupingExpanded = !_isGroupingExpanded),
                borderRadius: BorderRadius.circular(10),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColors.primaryEmerald,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.layers_outlined,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Expanded(
                                  child: Text(
                                    '📦 مارکیٹ کارڈ گروپنگ رولز',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 14,
                                      color: AppColors.primaryEmerald,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 1.5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(5),
                                    border: Border.all(
                                      color: AppColors.emeraldPillBorder,
                                    ),
                                  ),
                                  child: Text(
                                    '📱 ${widget.controller.mobileGroupingMatchKeys.length} | 🧊 ${widget.controller.generalGroupingMatchKeys.length}',
                                    style: const TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w900,
                                      color: AppColors.primaryEmerald,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'موبائل: $mobSummary',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textDark,
                              ),
                            ),
                            Text(
                              'جنرل: $genSummary',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        _isGroupingExpanded
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        color: AppColors.primaryEmerald,
                        size: 22,
                      ),
                    ],
                  ),
                ),
              ),
              if (_isGroupingExpanded) ...[
                const Divider(height: 1, color: AppColors.emeraldPillBorder),
                Padding(
                  padding: const EdgeInsets.all(7),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          _buildCategoryTabBtn(
                            0,
                            'موبائل گروپنگ (${widget.controller.mobileGroupingMatchKeys.length}/${mobOptions.length})',
                            Icons.phone_android_rounded,
                          ),
                          const SizedBox(width: 5),
                          _buildCategoryTabBtn(
                            1,
                            'جنرل اشیاء گروپنگ (${widget.controller.generalGroupingMatchKeys.length}/${genOptions.length})',
                            Icons.kitchen_outlined,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ...currentOptions.map((opt) {
                        final key = opt['key']!;
                        final label = opt['urduLabel']!;
                        final isChecked = currentKeys.contains(key);
                        return Container(
                          margin: const EdgeInsets.only(bottom: 4),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(7),
                            border: Border.all(
                              color: isChecked
                                  ? AppColors.primaryEmerald
                                  : AppColors.borderLight,
                            ),
                          ),
                          child: CheckboxListTile(
                            dense: true,
                            visualDensity: VisualDensity.compact,
                            contentPadding:
                                const EdgeInsets.symmetric(horizontal: 6),
                            activeColor: AppColors.primaryEmerald,
                            value: isChecked,
                            title: Text(
                              label,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w900,
                                color: AppColors.textDark,
                              ),
                            ),
                            onChanged: (val) => _onToggleAndAutoSync(
                              isMobile: isMobTab,
                              key: key,
                              selected: val ?? false,
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  void _showTagEditorDialog(
    BuildContext context, {
    required String title,
    required String helperNote,
    required ValueChanged<String> onSave,
    String initialText = '',
  }) {
    final ctrl = TextEditingController(text: initialText);
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Text(title,
              style:
                  const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(helperNote,
                  style: const TextStyle(
                      fontSize: 11.5, color: AppColors.textMuted)),
              const SizedBox(height: 8),
              TextField(
                controller: ctrl,
                autofocus: true,
                textAlign: TextAlign.right,
                style: const TextStyle(
                    fontSize: 14.5, fontWeight: FontWeight.bold),
                decoration: const InputDecoration(
                  labelText: 'عبارت لکھیں یا ترمیم کریں',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('منسوخ')),
            ElevatedButton(
              onPressed: () {
                onSave(ctrl.text);
                Navigator.pop(ctx);
              },
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryEmerald,
                  foregroundColor: Colors.white),
              child: const Text('محفوظ کریں'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCollapsibleUspStripCard() {
    final c = widget.controller;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.emeraldPillBorder, width: 1.3),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: () =>
                setState(() => _isUspCardExpanded = !_isUspCardExpanded),
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
              child: Row(
                children: [
                  const Icon(Icons.stars_rounded,
                      color: AppColors.primaryEmerald, size: 20),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      '⭐ اوپری USP / ہائپ پوائنٹس پٹی (${c.uspPointsList.length} پوائنٹس)',
                      style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 13.5,
                          color: AppColors.textDark),
                    ),
                  ),
                  Icon(
                      _isUspCardExpanded
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      color: AppColors.primaryEmerald),
                ],
              ),
            ),
          ),
          if (_isUspCardExpanded) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          title: const Text('پٹی دکھائیں',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 13)),
                          value: c.showUspStrip,
                          activeTrackColor: AppColors.primaryEmerald,
                          onChanged: c.setShowUspStrip,
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: () => _showTagEditorDialog(
                          context,
                          title: 'نیا USP پوائنٹ شامل کریں',
                          helperNote:
                              'ٹیگز: {plans} = کل پیکجز، {grace} = مہلت کے دن',
                          onSave: c.addUspPoint,
                        ),
                        icon: const Icon(Icons.add, size: 16),
                        label: const Text('نیا پوائنٹ',
                            style: TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w900)),
                        style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryEmerald,
                            foregroundColor: Colors.white,
                            visualDensity: VisualDensity.compact),
                      ),
                    ],
                  ),
                  if (c.showUspStrip) ...[
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      title: const Text('خودکار چلتی پٹی (Marquee)',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 13)),
                      value: c.uspMarqueeEnabled,
                      activeTrackColor: AppColors.primaryEmerald,
                      onChanged: c.setUspMarqueeEnabled,
                    ),
                    ...List.generate(
                        c.uspPointsList.length,
                        (i) => Container(
                              margin: const EdgeInsets.only(bottom: 5),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                  color: AppColors.warmTintEmerald,
                                  borderRadius: BorderRadius.circular(8)),
                              child: Row(
                                children: [
                                  Expanded(
                                      child: Text(c.uspPointsList[i],
                                          style: const TextStyle(
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w800))),
                                  IconButton(
                                    icon: const Icon(Icons.edit_outlined,
                                        size: 17,
                                        color: AppColors.primaryEmerald),
                                    visualDensity: VisualDensity.compact,
                                    onPressed: () => _showTagEditorDialog(
                                      context,
                                      title: 'ہائپ پوائنٹ ترمیم کریں',
                                      helperNote:
                                          'ٹیگز: {plans} = کل پیکجز، {grace} = مہلت کے دن',
                                      initialText: c.uspPointsList[i],
                                      onSave: (v) => c.editUspPoint(i, v),
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline,
                                        size: 17, color: AppColors.errorRed),
                                    visualDensity: VisualDensity.compact,
                                    onPressed: () => c.removeUspPoint(i),
                                  ),
                                ],
                              ),
                            )),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCollapsibleCardRibbonControl() {
    final c = widget.controller;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.emeraldPillBorder, width: 1.3),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: () => setState(
                () => _isCardRibbonExpanded = !_isCardRibbonExpanded),
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
              child: Row(
                children: [
                  const Icon(Icons.view_carousel_outlined,
                      color: AppColors.primaryEmerald, size: 20),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      '📱 کارڈ اسٹار بیج اور چلتی ہائپ پٹی (${c.cardMarqueeTagsList.length} ٹیگز)',
                      style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 13.5,
                          color: AppColors.textDark),
                    ),
                  ),
                  Icon(
                      _isCardRibbonExpanded
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      color: AppColors.primaryEmerald),
                ],
              ),
            ),
          ),
          if (_isCardRibbonExpanded) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<String>(
                    key: ValueKey('star_badge_${c.starPackageBadgeKey}'),
                    initialValue: c.starPackageBadgeKey,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: '⭐ کارڈ کے اندر فکس اسٹار پیکج بیج (مین سبز پٹی)',
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 9, vertical: 10),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8)),
                      filled: true,
                      fillColor: AppColors.warmTintEmerald,
                      isDense: true,
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'ZERO_ADV',
                        child: Text('⭐ بغیر ایڈوانس ماہانہ قسط (Zero Advance)'),
                      ),
                      DropdownMenuItem(
                        value: 'LOW_MONTHLY',
                        child: Text('📉 کم ترین ماہانہ قسط (مع ایڈوانس)'),
                      ),
                      DropdownMenuItem(
                        value: 'SHORT_DURATION',
                        child: Text('⏳ زیادہ سے زیادہ مدت (آسان طویل اقساط)'),
                      ),
                      DropdownMenuItem(
                        value: 'LOW_TOTAL',
                        child: Text('💰 نقد قیمت / کم کل مالیت'),
                      ),
                    ],
                    onChanged: (v) {
                      if (v != null) c.setStarPackageBadgeKey(v);
                    },
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          title: const Text('نیچے چلتی ہائپ ربن دکھائیں',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 13)),
                          value: c.showCardMarqueeRibbon,
                          activeTrackColor: AppColors.primaryEmerald,
                          onChanged: c.setShowCardMarqueeRibbon,
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: () => _showTagEditorDialog(
                          context,
                          title: 'نیا کارڈ ہائپ ٹیگ شامل کریں',
                          helperNote:
                              'ٹیگز: {zeroAdv}، {minMonthly}، {minMonths}، {minTotal}',
                          onSave: c.addCardMarqueeTag,
                        ),
                        icon: const Icon(Icons.add, size: 16),
                        label: const Text('نیا ٹیگ',
                            style: TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w900)),
                        style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryEmerald,
                            foregroundColor: Colors.white,
                            visualDensity: VisualDensity.compact),
                      ),
                    ],
                  ),
                  ...List.generate(
                      c.cardMarqueeTagsList.length,
                      (i) => Container(
                            margin: const EdgeInsets.only(bottom: 5),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                                color: AppColors.warmTintEmerald,
                                borderRadius: BorderRadius.circular(8)),
                            child: Row(
                              children: [
                                Expanded(
                                    child: Text(c.cardMarqueeTagsList[i],
                                        style: const TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w800))),
                                IconButton(
                                  icon: Icon(
                                    c.goldenMarqueeTagIndex == i
                                        ? Icons.star_rounded
                                        : Icons.star_outline_rounded,
                                    size: 20,
                                    color: c.goldenMarqueeTagIndex == i
                                        ? Colors.amber.shade800
                                        : Colors.grey,
                                  ),
                                  tooltip: 'گولڈن ہائی لائٹ ٹیگ بنائیں',
                                  visualDensity: VisualDensity.compact,
                                  onPressed: () =>
                                      c.setGoldenMarqueeTagIndex(i),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.edit_outlined,
                                      size: 17,
                                      color: AppColors.primaryEmerald),
                                  visualDensity: VisualDensity.compact,
                                  onPressed: () => _showTagEditorDialog(
                                    context,
                                    title: 'کارڈ ہائپ ٹیگ ترمیم کریں',
                                    helperNote:
                                        'ٹیگز: {zeroAdv}، {minMonthly}، {minMonths}، {minTotal}',
                                    initialText: c.cardMarqueeTagsList[i],
                                    onSave: (v) => c.editCardMarqueeTag(i, v),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline,
                                      size: 17, color: AppColors.errorRed),
                                  visualDensity: VisualDensity.compact,
                                  onPressed: () => c.removeCardMarqueeTag(i),
                                ),
                              ],
                            ),
                          )),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCollapsibleConditionsAndSortCard() {
    final c = widget.controller;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.emeraldPillBorder, width: 1.3),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: () => setState(
                () => _isConditionsExpanded = !_isConditionsExpanded),
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
              child: Row(
                children: [
                  const Icon(Icons.tune_rounded,
                      color: AppColors.primaryEmerald, size: 20),
                  const SizedBox(width: 7),
                  const Expanded(
                    child: Text(
                      '📋 پیکجز ترتیب، 4 شرائط، چیک تصویر و PNG رسید شیئر',
                      style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 13.5,
                          color: AppColors.textDark),
                    ),
                  ),
                  Icon(
                      _isConditionsExpanded
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      color: AppColors.primaryEmerald),
                ],
              ),
            ),
          ),
          if (_isConditionsExpanded) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<String>(
                    key: ValueKey('def_sort_${c.defaultPlanSortOrder}'),
                    initialValue: c.defaultPlanSortOrder,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'POS پیکجز کی بائے ڈیفالٹ ترتیب',
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 9, vertical: 10),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8)),
                      filled: true,
                      fillColor: Colors.white,
                      isDense: true,
                    ),
                    items: const [
                      DropdownMenuItem(
                          value: 'DEFAULT', child: Text('معیاری (کم مدت پہلے)')),
                      DropdownMenuItem(
                          value: 'LOW_MONTHLY', child: Text('کم قسط')),
                      DropdownMenuItem(
                          value: 'SHORTEST_DURATION', child: Text('کم مدت')),
                      DropdownMenuItem(
                          value: 'LOWEST_TOTAL', child: Text('کم کل رقم')),
                    ],
                    onChanged: (v) {
                      if (v != null) c.setDefaultPlanSortOrder(v);
                    },
                  ),
                  const SizedBox(height: 6),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: const Text(
                        '🧾 رسید مکمل ہونے پر ڈیجیٹل PNG امیج کارڈ واٹس ایپ شیئر آن رکھیں',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 13)),
                    value: c.enableWhatsappReceiptShare,
                    activeTrackColor: AppColors.primaryEmerald,
                    onChanged: c.setEnableWhatsappReceiptShare,
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: const Text(
                        '🏦 بینک چیک کی فرنٹ اور بیک تصویر لازمی رکھیں*',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 13)),
                    value: c.requireChequePhotos,
                    activeTrackColor: AppColors.primaryEmerald,
                    onChanged: c.setRequireChequePhotos,
                  ),
                  const Divider(height: 12),
                  const Text('4 بنیادی پیکجز کی قابلِ ترمیم یک سطری شرائط:',
                      style:
                          TextStyle(fontWeight: FontWeight.w900, fontSize: 13)),
                  const SizedBox(height: 6),
                  TextField(
                      controller: c.condChequeWithAdvCtrl,
                      maxLines: 2,
                      style: const TextStyle(
                          fontSize: 13.5, fontWeight: FontWeight.bold),
                      decoration: InputDecoration(
                          isDense: true,
                          labelText: '1. بینک چیک + ایڈوانس شرط',
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8)))),
                  const SizedBox(height: 6),
                  TextField(
                      controller: c.condChequeZeroAdvCtrl,
                      maxLines: 2,
                      style: const TextStyle(
                          fontSize: 13.5, fontWeight: FontWeight.bold),
                      decoration: InputDecoration(
                          isDense: true,
                          labelText: '2. بینک چیک + بغیر ایڈوانس شرط',
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8)))),
                  const SizedBox(height: 6),
                  TextField(
                      controller: c.condStampWithAdvCtrl,
                      maxLines: 2,
                      style: const TextStyle(
                          fontSize: 13.5, fontWeight: FontWeight.bold),
                      decoration: InputDecoration(
                          isDense: true,
                          labelText: '3. اسٹام پرنوٹ + ایڈوانس شرط',
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8)))),
                  const SizedBox(height: 6),
                  TextField(
                      controller: c.condStampZeroAdvCtrl,
                      maxLines: 2,
                      style: const TextStyle(
                          fontSize: 13.5, fontWeight: FontWeight.bold),
                      decoration: InputDecoration(
                          isDense: true,
                          labelText: '4. اسٹام پرنوٹ + بغیر ایڈوانس شرط',
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8)))),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    return Material(
      type: MaterialType.transparency,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFF94A3B8)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'دکان کا نام و عنوان (POS ایپ بار):',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: controller.shopNameCtrl,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 14.5),
                  decoration: InputDecoration(
                    labelText: 'دکان کا مرکزی نام',
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 10),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: controller.shopSubtitleCtrl,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 14),
                  decoration: InputDecoration(
                    labelText: 'ذیلی عنوان / شہر',
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 10),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                    isDense: true,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          _imagePickerCard(
            title: 'دکان کا لوگو (Shop Logo)',
            subtitle: 'POS ایپ بار کے دائیں کونے میں ظاہر ہوگا',
            currentUrl: controller.shopLogoUrl,
            isVisible: controller.showShopLogo,
            onToggleVisible: controller.setShowShopLogo,
            onUrlChanged: controller.setShopLogoUrl,
            onClear: () => controller.setShopLogoUrl(''),
            fallbackIcon: Icons.storefront_rounded,
            isPassport: false,
          ),
          const SizedBox(height: 8),
          _imagePickerCard(
            title: 'مالک کی پاسپورٹ سائز تصویر (Owner Photo)',
            subtitle: 'POS ایپ بار میں آپ کی شناختی تصویر کے طور پر نظر آئے گی',
            currentUrl: controller.ownerPhotoUrl,
            isVisible: controller.showOwnerPhoto,
            onToggleVisible: controller.setShowOwnerPhoto,
            onUrlChanged: controller.setOwnerPhotoUrl,
            onClear: () => controller.setOwnerPhotoUrl(''),
            fallbackIcon: Icons.person_rounded,
            isPassport: true,
          ),
          const SizedBox(height: 8),
          _buildCashSaleControlCard(),
          const SizedBox(height: 8),
          _buildCollapsibleGroupingCard(),
          const SizedBox(height: 8),
          _buildCollapsibleUspStripCard(),
          const SizedBox(height: 8),
          _buildCollapsibleCardRibbonControl(),
          const SizedBox(height: 8),
          _buildCollapsibleConditionsAndSortCard(),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFBEB),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.amber.shade700, width: 1.1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: const Text(
                    'لائیو چلنے والی نیوز ٹِکر پٹی (Ticker Bar) آن رکھیں',
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                  ),
                  value: controller.tickerEnabled,
                  activeTrackColor: AppColors.primaryEmerald,
                  onChanged: controller.setTickerEnabled,
                ),
                TextField(
                  controller: controller.tickerTextCtrl,
                  textAlign: TextAlign.right,
                  maxLines: 2,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 13.5),
                  decoration: InputDecoration(
                    isDense: true,
                    labelText: 'ٹِکر پٹی پر چلنے والا پیغام / اشتہار',
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 10),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFF94A3B8)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'POS مارکیٹ لسٹ میں آئٹمز کی نمائش کا کنٹرول:',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  visualDensity: VisualDensity.compact,
                  title: const Text(
                    '🏷️ کارڈز پر کیٹگری بیج (موبائل / جنرل) دکھائیں',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  value: controller.showCategoryBadge,
                  activeTrackColor: AppColors.primaryEmerald,
                  onChanged: controller.setShowCategoryBadge,
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  visualDensity: VisualDensity.compact,
                  title: const Text(
                    '📦 آرڈر پر دستیاب (On-Order) آئٹمز دکھائیں',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  value: controller.showOnOrderItems,
                  activeTrackColor: AppColors.primaryEmerald,
                  onChanged: controller.setShowOnOrderItems,
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  visualDensity: VisualDensity.compact,
                  title: const Text(
                    '🔒 بُک شدہ (Reserved) آئٹمز مع منتخب پیکج دکھائیں',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  value: controller.showReservedItems,
                  activeTrackColor: AppColors.primaryEmerald,
                  onChanged: controller.setShowReservedItems,
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  visualDensity: VisualDensity.compact,
                  title: const Text(
                    '✅ فروخت شدہ (Sold) آئٹمز مع فروخت شدہ پیکج دکھائیں',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  value: controller.showSoldItems,
                  activeTrackColor: AppColors.primaryEmerald,
                  onChanged: controller.setShowSoldItems,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}