import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/models/customer_deal_model.dart';
import 'customer_media_viewer_modal_ui.dart';

typedef DealMap = Map<String, dynamic>;

class CustomerDealCardUi extends StatelessWidget {
  final CustomerDealModel deal;
  final String? viewingProfileCnic;
  final VoidCallback onLoadIntoBucket;
  final VoidCallback onGenerateNotice;
  final VoidCallback onDeleteDeal;

  const CustomerDealCardUi({
    super.key,
    required this.deal,
    this.viewingProfileCnic,
    required this.onLoadIntoBucket,
    required this.onGenerateNotice,
    required this.onDeleteDeal,
  });

  Widget _buildMediaThumbnail(
    BuildContext context, {
    required String title,
    required String path,
    required IconData icon,
    Color? bgColor,
    Color? borderColor,
    Color? textColor,
  }) {
    if (path.trim().isEmpty) return const SizedBox.shrink();
    return InkWell(
      onTap: () => CustomerMediaViewerModalUi.show(
        context,
        title: title,
        imagePath: path.trim(),
      ),
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: bgColor ?? Colors.teal.shade50,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: borderColor ?? AppColors.primaryEmerald.withAlpha(100),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: textColor ?? AppColors.primaryEmerald),
            const SizedBox(width: 4),
            Text(
              title,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.bold,
                color: textColor ?? AppColors.primaryEmerald,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAllSnapshotFieldsDialog(BuildContext context) {
    final Map<String, String> allFields = {};
    deal.snapshotFieldValues.forEach((k, v) {
      if (v.trim().isNotEmpty && v.trim() != 'null') {
        allFields[k] = v.trim();
      }
    });
    deal.rawOrderSnapshot.forEach((k, v) {
      if (v != null && v is! List && v is! Map) {
        final s = v.toString().trim();
        if (s.isNotEmpty && s != 'null') {
          allFields.putIfAbsent('Order: $k', () => s);
        }
      }
    });
    for (int i = 0; i < deal.rawStockSnapshots.length; i++) {
      final st = deal.rawStockSnapshots[i];
      st.forEach((k, v) {
        if (v != null && v is! List && v is! Map) {
          final s = v.toString().trim();
          if (s.isNotEmpty && s != 'null') {
            allFields.putIfAbsent('Stock#${i + 1}: $k', () => s);
          }
        }
      });
    }

    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Text(
            'مکمل سنیپ شاٹ فیلڈز (${allFields.length})',
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 16,
              color: AppColors.primaryEmerald,
            ),
          ),
          content: SizedBox(
            width: 420,
            height: 440,
            child: allFields.isEmpty
                ? const Center(child: Text('کوئی اضافی فیلڈ محفوظ نہیں ملی۔'))
                : ListView.separated(
                    itemCount: allFields.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (_, idx) {
                      final entry = allFields.entries.elementAt(idx);
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 4,
                              child: Text(
                                entry.key,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              flex: 6,
                              child: Text(
                                entry.value,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textDark,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryEmerald,
                foregroundColor: Colors.white,
              ),
              child: const Text('بند کریں'),
            ),
          ],
        ),
      ),
    );
  }

  void _showAudioPlayerDialog(BuildContext context, String path, int index) {
    showDialog(
      context: context,
      builder: (_) => _AudioPlayerDialog(path: path, title: 'آڈیو بیان #${index + 1}'),
    );
  }

  void _showVideoPlayerDialog(BuildContext context, String path) {
    showDialog(
      context: context,
      builder: (_) => _VideoPlayerDialog(path: path),
    );
  }

  @override
  Widget build(BuildContext context) {
    final date = deal.createdAt.split('T').first;
    final delivList = deal.deliveryPhotoPaths;
    final signedList = deal.signedDocPhotoPaths;
    final audioList = deal.audioPaths;
    final videoList = deal.videoPaths;
    final int snapCount = deal.rawOrderSnapshot.isNotEmpty
        ? deal.rawOrderSnapshot.length
        : deal.snapshotFieldValues.length;
    final cleanViewCnic = (viewingProfileCnic ?? '').replaceAll('-', '').trim();
    final cleanCustCnic = deal.customerCnic.replaceAll('-', '').trim();
    final bool isGuarantorInThisDeal =
        cleanViewCnic.isNotEmpty && cleanViewCnic != cleanCustCnic;
    final guarantorName = deal.snapshotFieldValues['ضامن کا نام'] ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isGuarantorInThisDeal
              ? Colors.indigo.shade200
              : const Color(0xFFE2E8F0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  deal.mobileModel.isNotEmpty
                      ? deal.mobileModel
                      : 'موبائل قسط ڈیل',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: isGuarantorInThisDeal
                      ? Colors.indigo.shade50
                      : Colors.teal.shade50,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  isGuarantorInThisDeal
                      ? 'بطور ضامن (خریدار: ${deal.customerName})'
                      : 'بطور خریدار',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.bold,
                    color: isGuarantorInThisDeal
                        ? Colors.indigo.shade800
                        : AppColors.primaryEmerald,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  date,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Colors.black54,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              IconButton(
                icon: Icon(Icons.delete_outline,
                    size: 18, color: Colors.red.shade600),
                tooltip: 'یہ معاہدہ حذف کریں',
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: onDeleteDeal,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'IMEI نمبر: ${deal.imei.isNotEmpty ? deal.imei : "درج نہیں"}${guarantorName.isNotEmpty && !isGuarantorInThisDeal ? "  |  ضامن: $guarantorName" : ""}',
            style: const TextStyle(fontSize: 12, color: Colors.black87),
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              Text(
                'کل رقم: ${deal.totalAmount} روپے',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
              Text(
                'پیشگی: ${deal.advancePayment} روپے',
                style: const TextStyle(fontSize: 12, color: AppColors.successGreen),
              ),
              Text(
                'ماہانہ قسط: ${deal.monthlyInstallment} روپے',
                style: const TextStyle(fontSize: 12, color: Colors.redAccent),
              ),
            ],
          ),
          const Divider(height: 14),
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: InkWell(
              onTap: () => _showAllSnapshotFieldsDialog(context),
              borderRadius: BorderRadius.circular(7),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.warmTintEmerald,
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(color: AppColors.primaryEmerald, width: 1.2),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '📦 تمام محفوظ سنیپ شاٹ فیلڈز دیکھیں ($snapCount+)',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        color: AppColors.primaryEmerald,
                      ),
                    ),
                    const Icon(Icons.list_alt_rounded,
                        size: 18, color: AppColors.primaryEmerald),
                  ],
                ),
              ),
            ),
          ),
          if (delivList.isNotEmpty ||
              signedList.isNotEmpty ||
              audioList.isNotEmpty ||
              videoList.isNotEmpty) ...[
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (int i = 0; i < delivList.length; i++)
                  _buildMediaThumbnail(
                    context,
                    title: delivList.length == 1
                        ? 'موبائل وصولی فوٹو'
                        : 'موبائل وصولی (${i + 1})',
                    path: delivList[i],
                    icon: Icons.phone_android_outlined,
                  ),
                for (int i = 0; i < signedList.length; i++)
                  _buildMediaThumbnail(
                    context,
                    title: signedList.length == 1
                        ? 'سائن شدہ اسٹامپ'
                        : 'اسٹامپ صفحہ (${i + 1})',
                    path: signedList[i],
                    icon: Icons.description_outlined,
                  ),
                for (int i = 0; i < audioList.length; i++)
                  InkWell(
                    onTap: () => _showAudioPlayerDialog(context, audioList[i], i),
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.amber.shade50,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: Colors.amber.shade600),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.play_circle_fill_rounded,
                              size: 16, color: Colors.amber.shade900),
                          const SizedBox(width: 4),
                          Text(
                            'آڈیو بیان (${i + 1})',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                              color: Colors.amber.shade900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                for (int i = 0; i < videoList.length; i++)
                  InkWell(
                    onTap: () => _showVideoPlayerDialog(context, videoList[i]),
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.indigo.shade50,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: Colors.indigo.shade400),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.videocam_rounded,
                              size: 16, color: Colors.indigo.shade800),
                          const SizedBox(width: 4),
                          Text(
                            'ویڈیو کلپ (${i + 1})',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                              color: Colors.indigo.shade800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
          ],
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onLoadIntoBucket,
              icon: const Icon(Icons.upload_file_rounded, size: 17),
              label: const Text(
                'کاؤنٹر پر لوڈ کریں',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryEmerald,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AudioPlayerDialog extends StatefulWidget {
  final String path;
  final String title;
  const _AudioPlayerDialog({required this.path, required this.title});

  @override
  State<_AudioPlayerDialog> createState() => _AudioPlayerDialogState();
}

class _AudioPlayerDialogState extends State<_AudioPlayerDialog> {
  final AudioPlayer _player = AudioPlayer();
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _player.onPlayerStateChanged.listen((st) {
      if (mounted) setState(() => _isPlaying = st == PlayerState.playing);
    });
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        title: Text(widget.title, style: const TextStyle(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              iconSize: 56,
              color: AppColors.primaryEmerald,
              icon: Icon(_isPlaying
                  ? Icons.pause_circle_filled_rounded
                  : Icons.play_circle_fill_rounded),
              onPressed: () async {
                if (_isPlaying) {
                  await _player.pause();
                } else {
                  await _player.play(
                    (kIsWeb || widget.path.startsWith('http') || widget.path.startsWith('blob:'))
                        ? UrlSource(widget.path)
                        : DeviceFileSource(widget.path),
                  );
                }
              },
            ),
            Text(_isPlaying ? 'چل رہی ہے...' : 'سننے کے لیے پلے دبائیں'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('بند کریں'),
          ),
        ],
      ),
    );
  }
}

class _VideoPlayerDialog extends StatefulWidget {
  final String path;
  const _VideoPlayerDialog({required this.path});

  @override
  State<_VideoPlayerDialog> createState() => _VideoPlayerDialogState();
}

class _VideoPlayerDialogState extends State<_VideoPlayerDialog> {
  late VideoPlayerController _vp;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _vp = (kIsWeb || widget.path.startsWith('http') || widget.path.startsWith('blob:'))
        ? VideoPlayerController.networkUrl(Uri.parse(widget.path))
        : VideoPlayerController.file(File(widget.path));
    _vp.initialize().then((_) {
      if (mounted) {
        setState(() => _ready = true);
        _vp.play();
      }
    }).catchError((_) {});
  }

  @override
  void dispose() {
    _vp.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.black,
      child: _ready
          ? AspectRatio(
              aspectRatio: _vp.value.aspectRatio,
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  VideoPlayer(_vp),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: Icon(
                          _vp.value.isPlaying ? Icons.pause : Icons.play_arrow,
                          color: Colors.white,
                        ),
                        onPressed: () => setState(
                          () => _vp.value.isPlaying ? _vp.pause() : _vp.play(),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ],
              ),
            )
          : const SizedBox(
              height: 180,
              child: Center(child: CircularProgressIndicator(color: Colors.white)),
            ),
    );
  }
}