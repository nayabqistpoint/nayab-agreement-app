import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/portable_image_ui.dart';
import 'components/cnic_scanner_crop_dialog_ui.dart';
import 'services/cnic_mlkit_scanner_service.dart';
import 'models/cnic_card_slot_model.dart';

class CnicStudioResult {
  final String headerTitle;
  final String footerText;
  final bool showFooter;
  final List<CnicCardSlotModel> cards;
  const CnicStudioResult({
    required this.headerTitle,
    required this.footerText,
    required this.showFooter,
    required this.cards,
  });
}

class CnicStudioPage extends StatefulWidget {
  final String initialHeader;
  final String initialFooter;
  final bool initialShowFooter;
  final List<CnicCardSlotModel> initialCards;
  const CnicStudioPage({
    super.key,
    required this.initialHeader,
    required this.initialFooter,
    required this.initialShowFooter,
    required this.initialCards,
  });
  @override
  State<CnicStudioPage> createState() => _CnicStudioPageState();
}

class _CnicStudioPageState extends State<CnicStudioPage> {
  late final TextEditingController _headerCtrl;
  late final TextEditingController _footerCtrl;
  late bool _showFooter;
  late List<CnicCardSlotModel> _cards;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _headerCtrl = TextEditingController(text: widget.initialHeader);
    _footerCtrl = TextEditingController(text: widget.initialFooter);
    _showFooter = widget.initialShowFooter;
    _cards = widget.initialCards
        .map((c) => CnicCardSlotModel.fromMap(c.toMap()))
        .toList();
  }

  @override
  void dispose() {
    _headerCtrl.dispose();
    _footerCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage(
    CnicCardSlotModel card,
    bool isFront,
    ImageSource src,
  ) async {
    try {
      if (CnicMlkitScannerService.isSupported) {
        final scannedPath = await CnicMlkitScannerService.scanDocument(
          allowGalleryImport: true,
        );
        if (scannedPath != null && scannedPath.isNotEmpty && mounted) {
          setState(() {
            if (isFront) {
              card.frontUrl = scannedPath;
            } else {
              card.backUrl = scannedPath;
            }
          });
        }
        return;
      }

      final file = await _picker.pickImage(source: src, imageQuality: 85);
      if (file == null) return;
      final path = kIsWeb
          ? 'data:image/jpeg;base64,${base64Encode(await file.readAsBytes())}'
          : file.path;

      if (!mounted) return;
      final edited = await CnicScannerCropDialogUi.show(
        context,
        imagePathOrDataUrl: path,
        title: isFront
            ? 'فرنٹ سائیڈ ایڈجسٹ و سیدھا کریں'
            : 'بیک سائیڈ ایڈجسٹ و سیدھا کریں',
      );
      if (!mounted) return;
      final finalPath = edited ?? path;
      setState(() {
        if (isFront) {
          card.frontUrl = finalPath;
        } else {
          card.backUrl = finalPath;
        }
      });
    } catch (_) {}
  }

  void _addNewCard() {
    final idx = _cards.length + 1;
    setState(() {
      _cards.add(
        CnicCardSlotModel(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          title: '$idx. شناختی کارڈ',
        ),
      );
    });
  }

  Widget _imageSlot(CnicCardSlotModel card, String label, bool isFront) {
    final url = (isFront ? card.frontUrl : card.backUrl)?.trim() ?? '';
    final hasImg = url.isNotEmpty && url != 'null';
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: hasImg ? AppColors.primaryEmerald : Colors.grey.shade400,
          ),
        ),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: SizedBox(
                height: 82,
                width: double.infinity,
                child: hasImg
                    ? PortableImageUi(pathOrUrl: url, fit: BoxFit.contain)
                    : Center(
                        child: Text(
                          label,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black45,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 5),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                InkWell(
                  onTap: () => _pickImage(card, isFront, ImageSource.camera),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primaryEmerald,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: const Icon(Icons.camera_alt_rounded,
                        size: 15, color: Colors.white),
                  ),
                ),
                const SizedBox(width: 6),
                InkWell(
                  onTap: () => _pickImage(card, isFront, ImageSource.gallery),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(5),
                      border: Border.all(color: AppColors.primaryEmerald),
                    ),
                    child: const Icon(Icons.photo_library_outlined,
                        size: 15, color: AppColors.primaryEmerald),
                  ),
                ),
                if (hasImg) ...[
                  const SizedBox(width: 6),
                  InkWell(
                    onTap: () async {
                      final edited = await CnicScannerCropDialogUi.show(
                        context,
                        imagePathOrDataUrl: url,
                        title: label,
                      );
                      if (edited != null && mounted) {
                        setState(() {
                          if (isFront) {
                            card.frontUrl = edited;
                          } else {
                            card.backUrl = edited;
                          }
                        });
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.amber.shade100,
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(color: Colors.amber.shade700),
                      ),
                      child: Icon(Icons.crop_rotate_rounded,
                          size: 15, color: Colors.amber.shade900),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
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
            'شناختی کارڈ اسٹوڈیو (ایڈٹ موڈ)',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
          ),
          backgroundColor: AppColors.primaryEmerald,
          foregroundColor: Colors.white,
          actions: [
            TextButton.icon(
              onPressed: () {
                Navigator.pop(
                  context,
                  CnicStudioResult(
                    headerTitle: _headerCtrl.text.trim(),
                    footerText: _footerCtrl.text.trim(),
                    showFooter: _showFooter,
                    cards: _cards,
                  ),
                );
              },
              icon: const Icon(Icons.check_circle,
                  color: AppColors.goldHighlight, size: 19),
              label: const Text(
                'کاؤنٹر پر بھیجیں',
                style: TextStyle(
                  color: AppColors.goldHighlight,
                  fontWeight: FontWeight.bold,
                  fontSize: 13.5,
                ),
              ),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(10),
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _headerCtrl,
                    decoration: const InputDecoration(
                      labelText: 'صفحے کی ہیڈنگ (اختیاری)',
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 6),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: const Text(
                      'نیچے دستخط / انگوٹھے کی لائن دکھائیں',
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                    value: _showFooter,
                    activeTrackColor: AppColors.primaryEmerald,
                    onChanged: (v) => setState(() => _showFooter = v),
                  ),
                  if (_showFooter)
                    TextField(
                      controller: _footerCtrl,
                      decoration: const InputDecoration(
                        labelText: 'دستخط لائن عبارت',
                        isDense: true,
                        border: OutlineInputBorder(),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            if (_cards.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: const Text(
                  'اس وقت کوئی شناختی کارڈ شامل نہیں ہے۔\nنیچے "+ نیا شناختی کارڈ شامل کریں" بٹن دبائیں۔',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black54, fontSize: 14),
                ),
              ),
            ...List.generate(_cards.length, (i) {
              final card = _cards[i];
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border:
                      Border.all(color: AppColors.primaryEmerald.withAlpha(110)),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            initialValue: card.title,
                            decoration: const InputDecoration(
                              labelText: 'عنوان (مثلاً: خریدار / ضامن / گواہ)',
                              isDense: true,
                              border: OutlineInputBorder(),
                            ),
                            onChanged: (v) => card.title = v,
                          ),
                        ),
                        const SizedBox(width: 6),
                        IconButton(
                          icon: const Icon(Icons.delete_outline,
                              color: AppColors.errorRed),
                          onPressed: () => setState(() => _cards.removeAt(i)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            initialValue: card.name,
                            decoration: const InputDecoration(
                              labelText: 'نام (اختیاری)',
                              isDense: true,
                              border: OutlineInputBorder(),
                            ),
                            onChanged: (v) => card.name = v,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextFormField(
                            initialValue: card.cnic,
                            decoration: const InputDecoration(
                              labelText: 'شناختی کارڈ نمبر',
                              isDense: true,
                              border: OutlineInputBorder(),
                            ),
                            onChanged: (v) => card.cnic = v,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _imageSlot(card, 'فرنٹ سائیڈ (Front)', true),
                        const SizedBox(width: 8),
                        _imageSlot(card, 'بیک سائیڈ (Back)', false),
                      ],
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _addNewCard,
          backgroundColor: AppColors.primaryEmerald,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.add_card_rounded),
          label: const Text(
            'نیا شناختی کارڈ شامل کریں',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}