import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/box_names.dart';
import '../../core/database/hive_box_manager.dart';
import '../../core/models/customer_profile_model.dart';
import '../customer_detail/args/customer_detail_args.dart';
import '../customer_detail/customer_detail_page.dart';
import 'components/customer_profile_tile_ui.dart';
import 'services/customer_directory_service.dart';

class CustomerDirectoryPage extends StatefulWidget {
  const CustomerDirectoryPage({super.key});

  @override
  State<CustomerDirectoryPage> createState() => _CustomerDirectoryPageState();
}

class _CustomerDirectoryPageState extends State<CustomerDirectoryPage> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = '';
  String _roleFilter = 'ALL'; // ALL, CUSTOMER, GUARANTOR, SUPPLIER
  bool _isSelectionMode = false;
  final Set<String> _selectedIds = {};

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _applyCnicToSearch(String cnic) {
    final clean = cnic.trim();
    if (clean.isEmpty) return;
    _searchCtrl.text = clean;
    setState(() => _searchQuery = clean);
  }

  bool _isSupplier(CustomerProfileModel c) =>
      c.id.startsWith('SUP_') || c.role.contains('سپلائر');

  bool _isGuarantor(CustomerProfileModel c) =>
      !_isSupplier(c) && c.role.startsWith('ضامن');

  List<CustomerProfileModel> _getFilteredList() {
    final all = CustomerDirectoryService.getAllActiveProfiles();
    final roleFiltered = all.where((c) {
      if (_roleFilter == 'SUPPLIER') return _isSupplier(c);
      if (_roleFilter == 'GUARANTOR') return _isGuarantor(c);
      if (_roleFilter == 'CUSTOMER') return !_isSupplier(c) && !_isGuarantor(c);
      return true;
    }).toList();

    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return roleFiltered;
    final cleanQ = q.replaceAll('-', '');
    final custBox = HiveBoxManager.getBox(BoxNames.customersBox);
    return roleFiltered.where((c) {
      final nameMatch = c.fullName.toLowerCase().contains(q);
      final cnicMatch = c.cnic.replaceAll('-', '').toLowerCase().contains(cleanQ);
      final phoneMatch = c.phone.contains(q);
      bool linkedGuarantorMatch = false;
      final raw = custBox.get(c.id);
      if (raw is Map) {
        final gCnic = (raw['linkedGuarantorCnic']?.toString() ?? '')
            .replaceAll('-', '')
            .toLowerCase();
        final gName = (raw['linkedGuarantorName']?.toString() ?? '').toLowerCase();
        linkedGuarantorMatch = gCnic.contains(cleanQ) || gName.contains(q);
      }
      return nameMatch || cnicMatch || phoneMatch || linkedGuarantorMatch;
    }).toList();
  }

  void _toggleSelection(String id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
        if (_selectedIds.isEmpty) _isSelectionMode = false;
      } else {
        _selectedIds.add(id);
        _isSelectionMode = true;
      }
    });
  }

  void _selectAll(List<CustomerProfileModel> visibleList) {
    setState(() {
      _isSelectionMode = true;
      _selectedIds.addAll(visibleList.map((e) => e.id));
    });
  }

  void _exitSelectionMode() {
    setState(() {
      _isSelectionMode = false;
      _selectedIds.clear();
    });
  }

  void _confirmBatchDelete() {
    if (_selectedIds.isEmpty) return;
    final count = _selectedIds.length;
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Text(
            '$count منتخب ریکارڈز حذف کریں؟',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          content: const Text(
            'کیا آپ واقعی منتخب کردہ تمام افراد اور ان کے منسلک معاہدات کو ہمیشہ کے لیے حذف کرنا چاہتے ہیں؟',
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
                final messenger = ScaffoldMessenger.of(context);
                final toDelete = Set<String>.from(_selectedIds);
                await CustomerDirectoryService.deleteCustomersAndDeals(toDelete);
                if (ctx.mounted) dialogNav.pop();
                if (!mounted) return;
                _exitSelectionMode();
                messenger.showSnackBar(
                  SnackBar(
                    content: Text('✅ $count ریکارڈز کامیابی سے حذف کر دیے گئے'),
                    backgroundColor: AppColors.successGreen,
                  ),
                );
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

  Widget _filterChip(String key, String label, int count, Color activeColor) {
    final isSel = _roleFilter == key;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _roleFilter = key),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
          decoration: BoxDecoration(
            color: isSel ? activeColor : Colors.white,
            borderRadius: BorderRadius.circular(9),
            border: Border.all(
              color: isSel ? activeColor : AppColors.borderLight,
              width: 1.2,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            '$label ($count)',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w900,
              color: isSel ? Colors.white : AppColors.textDark,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: HiveBoxManager.listenToBox(BoxNames.customersBox),
      builder: (context, custBox, child) {
        final all = CustomerDirectoryService.getAllActiveProfiles();
        final supCount = all.where(_isSupplier).length;
        final guarCount = all.where(_isGuarantor).length;
        final custCount = all.length - supCount - guarCount;
        final list = _getFilteredList();

        return Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            backgroundColor: AppColors.backgroundLight,
            appBar: AppBar(
              title: Text(
                _isSelectionMode
                    ? '${_selectedIds.length} منتخب شدہ'
                    : 'کسٹمر، ضامن و سپلائر ڈائریکٹری (${list.length})',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17.5),
              ),
              backgroundColor: _isSelectionMode
                  ? Colors.blueGrey.shade800
                  : AppColors.primaryEmerald,
              foregroundColor: Colors.white,
              leading: _isSelectionMode
                  ? IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: _exitSelectionMode,
                    )
                  : null,
              actions: [
                if (_isSelectionMode) ...[
                  IconButton(
                    icon: const Icon(Icons.select_all),
                    tooltip: 'سب منتخب کریں',
                    onPressed: () => _selectAll(list),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline),
                    tooltip: 'منتخب حذف کریں',
                    onPressed: _confirmBatchDelete,
                  ),
                ] else if (list.isNotEmpty)
                  IconButton(
                    icon: const Icon(Icons.checklist_rtl),
                    tooltip: 'ملٹی سلیکٹ / حذف موڈ',
                    onPressed: () => setState(() => _isSelectionMode = true),
                  ),
              ],
            ),
            body: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 10, 10, 6),
                  child: TextField(
                    controller: _searchCtrl,
                    textAlign: TextAlign.right,
                    onChanged: (val) => setState(() => _searchQuery = val),
                    decoration: InputDecoration(
                      hintText: 'نام، شناختی کارڈ یا فون سے تلاش کریں...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 18),
                              onPressed: () {
                                _searchCtrl.clear();
                                setState(() => _searchQuery = '');
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
                  child: Row(
                    children: [
                      _filterChip('ALL', 'سب', all.length, AppColors.primaryEmerald),
                      const SizedBox(width: 5),
                      _filterChip('CUSTOMER', 'گاہک', custCount, AppColors.primaryEmerald),
                      const SizedBox(width: 5),
                      _filterChip('GUARANTOR', 'ضامن', guarCount, Colors.indigo.shade700),
                      const SizedBox(width: 5),
                      _filterChip('SUPPLIER', 'سپلائر', supCount, Colors.amber.shade800),
                    ],
                  ),
                ),
                Expanded(
                  child: list.isEmpty
                      ? const Center(
                          child: Text(
                            'اس کیٹیگری میں کوئی ریکارڈ نہیں ملا۔',
                            style: TextStyle(color: AppColors.textMuted),
                          ),
                        )
                      : ListView.builder(
                          itemCount: list.length,
                          itemBuilder: (context, index) {
                            final p = list[index];
                            final isSelected = _selectedIds.contains(p.id);
                            return CustomerProfileTileUi(
                              customer: p,
                              isSelectionMode: _isSelectionMode,
                              isSelected: isSelected,
                              onCnicTap: _applyCnicToSearch,
                              onLongPress: () => _toggleSelection(p.id),
                              onTap: () {
                                if (_isSelectionMode) {
                                  _toggleSelection(p.id);
                                } else {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => CustomerDetailPage(
                                        args: CustomerDetailArgs(
                                          customerId: p.id,
                                          customerCnic: p.cnic,
                                        ),
                                      ),
                                    ),
                                  );
                                }
                              },
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
