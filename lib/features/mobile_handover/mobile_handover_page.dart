import 'dart:convert';
import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';
import '../../core/constants/app_colors.dart';
import 'mobile_handover_controller.dart';
import 'services/handover_media_service.dart';

class MobileHandoverResult {
  final List<String> deliveryPhotoPaths;
  final List<String> signedDocPhotoPaths;
  final List<String> audioPaths;
  final List<String> videoPaths;
  final bool completeHandover;

  const MobileHandoverResult({
    required this.deliveryPhotoPaths,
    required this.signedDocPhotoPaths,
    required this.audioPaths,
    required this.videoPaths,
    this.completeHandover = false,
  });
}

class MobileHandoverPage extends StatefulWidget {
  final String customerName;
  final List<String> initialDeliveryPhotos;
  final List<String> initialSignedDocPhotos;
  final List<String> initialAudioPaths;
  final List<String> initialVideoPaths;

  const MobileHandoverPage({
    super.key,
    required this.customerName,
    this.initialDeliveryPhotos = const [],
    this.initialSignedDocPhotos = const [],
    this.initialAudioPaths = const [],
    this.initialVideoPaths = const [],
  });

  @override
  State<MobileHandoverPage> createState() => _MobileHandoverPageState();
}

class _MobileHandoverPageState extends State<MobileHandoverPage> {
  late final MobileHandoverController _c;
  final AudioPlayer _audioPlayer = AudioPlayer();
  String? _playingAudioPath;
  bool _isAudioPlaying = false;

  @override
  void initState() {
    super.initState();
    _c = MobileHandoverController(
      initialDeliveryPhotos: widget.initialDeliveryPhotos,
      initialSignedDocPhotos: widget.initialSignedDocPhotos,
      initialAudioPaths: widget.initialAudioPaths,
      initialVideoPaths: widget.initialVideoPaths,
    );
    _c.addListener(() {
      if (mounted) setState(() {});
    });
    _audioPlayer.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() => _isAudioPlaying = state == PlayerState.playing);
      }
    });
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    _c.dispose();
    super.dispose();
  }

  Future<void> _togglePlayAudio(String path) async {
    if (_playingAudioPath == path && _isAudioPlaying) {
      await _audioPlayer.pause();
    } else {
      _playingAudioPath = path;
      await _audioPlayer.play(
        kIsWeb ? UrlSource(path) : DeviceFileSource(path),
      );
    }
    if (mounted) setState(() {});
  }

  void _openVideoPreview(String path) {
    showDialog(
      context: context,
      builder: (_) => _VideoPreviewDialog(path: path),
    );
  }

  Widget _buildThumb(String path) {
    if (HandoverMediaService.isPdfEntry(path)) {
      return Container(
        color: const Color(0xFFFEF2F2),
        alignment: Alignment.center,
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.picture_as_pdf_rounded, color: Colors.red, size: 30),
            Text('PDF', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.red)),
          ],
        ),
      );
    }
    if (path.startsWith('data:image')) {
      try {
        final commaIdx = path.indexOf(',');
        return Image.memory(base64Decode(path.substring(commaIdx + 1)), fit: BoxFit.cover);
      } catch (_) {
        return const Icon(Icons.broken_image, color: Colors.red);
      }
    }
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return Image.network(path, fit: BoxFit.cover);
    }
    return kIsWeb
        ? Image.network(path, fit: BoxFit.cover)
        : Image.file(File(path), fit: BoxFit.cover);
  }

  Widget _photoSection({
    required String title,
    required String subtitle,
    required IconData icon,
    required List<String> items,
    required VoidCallback onCamera,
    required VoidCallback onGallery,
    VoidCallback? onPdf,
    required Function(int) onEdit,
    required Function(int) onRemove,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: AppColors.cardSurface, borderRadius: BorderRadius.circular(12), border: Border.all(color: items.isNotEmpty ? AppColors.successGreen : AppColors.borderLight, width: 1.3)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.primaryEmerald, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('$title (${items.length})', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AppColors.primaryEmerald)),
                    Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: onCamera,
                icon: Icon(onPdf != null ? Icons.document_scanner_rounded : Icons.camera_alt_outlined, size: 17),
                label: Text(onPdf != null ? 'اسکین / کیمرہ' : 'کیمرہ'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primaryEmerald,
                  side: const BorderSide(color: AppColors.primaryEmerald),
                ),
              ),
              ElevatedButton.icon(
                onPressed: onGallery,
                icon: const Icon(Icons.photo_library_outlined, size: 17),
                label: const Text('گیلری'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryEmerald,
                  foregroundColor: Colors.white,
                ),
              ),
              if (onPdf != null)
                ElevatedButton.icon(
                  onPressed: onPdf,
                  icon: const Icon(Icons.picture_as_pdf_rounded, size: 17),
                  label: const Text('PDF فائل'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.shade700,
                    foregroundColor: Colors.white,
                  ),
                ),
            ],
          ),
          if (items.isNotEmpty) ...[
            const SizedBox(height: 10),
            SizedBox(
              height: 86,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, idx) {
                  final isPdf = HandoverMediaService.isPdfEntry(items[idx]);
                  return Stack(
                    children: [
                      InkWell(
                        onTap: isPdf ? null : () => onEdit(idx),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            width: 82,
                            height: 82,
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: isPdf ? Colors.red.shade400 : AppColors.primaryEmerald,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: _buildThumb(items[idx]),
                          ),
                        ),
                      ),
                      if (!isPdf)
                        Positioned(
                          bottom: 2,
                          right: 2,
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(4)),
                            child: const Icon(Icons.crop_rotate_rounded, size: 12, color: Colors.white),
                          ),
                        ),
                      Positioned(
                        top: 2,
                        left: 2,
                        child: GestureDetector(
                          onTap: () => onRemove(idx),
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                            child: const Icon(Icons.close, size: 13, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        Navigator.pop(
          context,
          MobileHandoverResult(
            deliveryPhotoPaths: _c.deliveryPhotoPaths,
            signedDocPhotoPaths: _c.signedDocPhotoPaths,
            audioPaths: _c.audioPaths,
            videoPaths: _c.videoPaths,
            completeHandover: false,
          ),
        );
      },
      child: Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.backgroundLight,
        appBar: AppBar(
          title: Text('موبائل حوالگی: ${widget.customerName}'),
          backgroundColor: AppColors.primaryEmerald,
          foregroundColor: Colors.white,
        ),
        body: ListView(
          padding: const EdgeInsets.all(10),
          children: [
            _photoSection(
              title: 'موبائل وصولی تصاویر *',
              subtitle: 'گاہک اور موبائل باکس کی کم از کم 1 تصویر لازمی ہے',
              icon: Icons.camera_alt_outlined,
              items: _c.deliveryPhotoPaths,
              onCamera: () => _c.addDeliveryPhotos(context, ImageSource.camera),
              onGallery: () => _c.addDeliveryPhotos(context, ImageSource.gallery),
              onEdit: (idx) => _c.editDeliveryPhotoAt(context, idx),
              onRemove: _c.removeDeliveryPhotoAt,
            ),
            _photoSection(
              title: 'سائن شدہ اسٹامپ و دستاویزات *',
              subtitle: 'کیمرہ اسکین، گیلری تصویر یا PDF — تینوں میں سے کوئی بھی کم از کم 1 لازمی ہے',
              icon: Icons.document_scanner_outlined,
              items: _c.signedDocPhotoPaths,
              onCamera: () => _c.addSignedDocPhotos(context, ImageSource.camera),
              onGallery: () => _c.addSignedDocPhotos(context, ImageSource.gallery),
              onPdf: _c.addSignedPdfs,
              onEdit: (idx) => _c.editSignedDocPhotoAt(context, idx),
              onRemove: _c.removeSignedDocPhotoAt,
            ),
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: AppColors.cardSurface, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.borderLight, width: 1.3)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.mic_rounded, color: AppColors.primaryEmerald, size: 22),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text('آڈیو بیان (${_c.audioPaths.length})', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AppColors.primaryEmerald)),
                      ),
                      ElevatedButton.icon(
                        onPressed: _c.toggleAudioRecording,
                        icon: Icon(_c.isRecordingAudio ? Icons.stop_rounded : Icons.mic_rounded, size: 18),
                        label: Text(_c.isRecordingAudio ? 'روکیں' : 'ریکارڈ کریں'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _c.isRecordingAudio ? AppColors.errorRed : AppColors.primaryEmerald,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  if (_c.audioPaths.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    ...List.generate(_c.audioPaths.length, (i) {
                      final p = _c.audioPaths[i];
                      final playingThis = _playingAudioPath == p && _isAudioPlaying;
                      return ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: IconButton(
                          icon: Icon(
                            playingThis ? Icons.pause_circle_filled_rounded : Icons.play_circle_fill_rounded,
                            color: AppColors.primaryEmerald,
                            size: 32,
                          ),
                          onPressed: () => _togglePlayAudio(p),
                        ),
                        title: Text('آڈیو ریکارڈنگ #${i + 1}', style: const TextStyle(fontWeight: FontWeight.bold)),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline, color: AppColors.errorRed),
                          onPressed: () => _c.removeAudioAt(i),
                        ),
                      );
                    }),
                  ],
                ],
              ),
            ),
            Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: AppColors.cardSurface, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.borderLight, width: 1.3)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.videocam_rounded, color: AppColors.primaryEmerald, size: 22),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text('ویڈیو ثبوت (${_c.videoPaths.length})', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AppColors.primaryEmerald)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _c.addVideo(ImageSource.camera),
                          icon: const Icon(Icons.videocam_outlined, size: 18),
                          label: const Text('ویڈیو بنائیں'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primaryEmerald,
                            side: const BorderSide(color: AppColors.primaryEmerald),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _c.addVideo(ImageSource.gallery),
                          icon: const Icon(Icons.video_library_outlined, size: 18),
                          label: const Text('گیلری سے ویڈیو'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryEmerald,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (_c.videoPaths.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    ...List.generate(_c.videoPaths.length, (i) {
                      final p = _c.videoPaths[i];
                      return ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: IconButton(
                          icon: const Icon(Icons.play_arrow_rounded, color: AppColors.primaryEmerald, size: 30),
                          onPressed: () => _openVideoPreview(p),
                        ),
                        title: Text('ویڈیو کلپ #${i + 1}', style: const TextStyle(fontWeight: FontWeight.bold)),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline, color: AppColors.errorRed),
                          onPressed: () => _c.removeVideoAt(i),
                        ),
                      );
                    }),
                  ],
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: ElevatedButton.icon(
              onPressed: _c.canSubmit
                  ? () => Navigator.pop(
                        context,
                        MobileHandoverResult(
                          deliveryPhotoPaths: _c.deliveryPhotoPaths,
                          signedDocPhotoPaths: _c.signedDocPhotoPaths,
                          audioPaths: _c.audioPaths,
                          videoPaths: _c.videoPaths,
                          completeHandover: true,
                        ),
                      )
                  : null,
              icon: const Icon(Icons.verified_rounded, size: 22),
              label: const Text(
                'مکمل، لاک اور کاؤنٹر خالی کریں',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryEmerald,
                disabledBackgroundColor: Colors.grey.shade400,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
        ),
      ),
      ),
    );
  }
}
class _VideoPreviewDialog extends StatefulWidget {
  final String path;
  const _VideoPreviewDialog({required this.path});

  @override
  State<_VideoPreviewDialog> createState() => _VideoPreviewDialogState();
}

class _VideoPreviewDialogState extends State<_VideoPreviewDialog> {
  late VideoPlayerController _vp;
  bool _ready = false;
  String? _errorMsg;

  @override
  void initState() {
    super.initState();
    _vp = (kIsWeb || widget.path.startsWith('http') || widget.path.startsWith('blob:'))
        ? VideoPlayerController.networkUrl(Uri.parse(widget.path))
        : VideoPlayerController.file(File(widget.path));
    _vp.initialize().timeout(const Duration(seconds: 12)).then((_) {
      if (mounted) {
        setState(() => _ready = true);
        _vp.play();
      }
    }).catchError((e) {
      if (mounted) {
        setState(() => _errorMsg = 'یہ ویڈیو فارمیٹ کروم ویب پر سپورٹ نہیں ہے یا لوڈ ہونے میں وقت لگ رہا ہے۔ اینڈرائیڈ ایپ پر یہ بالکل ٹھیک چلے گی۔');
      }
    });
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
                        icon: Icon(_vp.value.isPlaying ? Icons.pause : Icons.play_arrow, color: Colors.white),
                        onPressed: () {
                          setState(() => _vp.value.isPlaying ? _vp.pause() : _vp.play());
                        },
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
          : SizedBox(
              height: 200,
              child: Center(child: _errorMsg != null ? Padding(padding: const EdgeInsets.all(16), child: Column(mainAxisSize: MainAxisSize.min, children: [Text(_errorMsg!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white)), const SizedBox(height: 12), TextButton(onPressed: () => Navigator.pop(context), child: const Text('بند کریں', style: TextStyle(color: Colors.amber)))])) : const CircularProgressIndicator(color: Colors.white)),
            ),
    );
  }
}




