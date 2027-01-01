import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import '../../../core/constants/app_colors.dart';

class CnicScannerCropDialogUi extends StatefulWidget {
  final String imagePathOrDataUrl;
  final String title;

  const CnicScannerCropDialogUi({
    super.key,
    required this.imagePathOrDataUrl,
    this.title = 'شناختی کارڈ ایڈجسٹ و سیدھا کریں',
  });

  static Future<String?> show(
    BuildContext context, {
    required String imagePathOrDataUrl,
    String title = 'شناختی کارڈ ایڈجسٹ و سیدھا کریں',
  }) {
    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => CnicScannerCropDialogUi(
        imagePathOrDataUrl: imagePathOrDataUrl,
        title: title,
      ),
    );
  }

  @override
  State<CnicScannerCropDialogUi> createState() =>
      _CnicScannerCropDialogUiState();
}

class _CnicScannerCropDialogUiState extends State<CnicScannerCropDialogUi> {
  Uint8List? _bytes;
  Uint8List? _previewBytes;
  bool _isProcessing = false;
  bool _showPreview = false;
  int _imgW = 1;
  int _imgH = 1;
  int _quarterTurns = 0;

  List<Offset> _corners = [
    const Offset(0.02, 0.02),
    const Offset(0.98, 0.02),
    const Offset(0.98, 0.98),
    const Offset(0.02, 0.98),
  ];

  @override
  void initState() {
    super.initState();
    _loadBytes();
  }

  Future<void> _loadBytes() async {
    try {
      Uint8List data;
      final src = widget.imagePathOrDataUrl.trim();
      if (src.startsWith('data:image')) {
        final idx = src.indexOf(',');
        data = base64Decode(src.substring(idx + 1));
      } else {
        data = await File(src).readAsBytes();
      }
      final info = await compute(_prepareAndAutoDetectWorker, data);
      if (mounted && info != null) {
        final detected = (info['corners'] as List)
            .map((e) => Offset((e as List)[0] as double, e[1] as double))
            .toList();
        setState(() {
          _bytes = info['bytes'] as Uint8List;
          _imgW = info['w'] as int;
          _imgH = info['h'] as int;
          _corners = detected;
        });
      }
    } catch (_) {}
  }

  Future<void> _runAutoDetect() async {
    if (_bytes == null || _isProcessing) return;
    setState(() => _isProcessing = true);
    try {
      final detected = await compute(_autoDetectRotatedWorker, {
        'bytes': _bytes!,
        'turns': _quarterTurns,
      });
      if (mounted && detected != null) {
        setState(() {
          _corners = detected
              .map((e) => Offset(e[0], e[1]))
              .toList();
        });
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  void _rotate90Instant() {
    if (_bytes == null || _isProcessing) return;
    setState(() {
      _quarterTurns = (_quarterTurns + 1) % 4;
      _corners = [
        const Offset(0.02, 0.02),
        const Offset(0.98, 0.02),
        const Offset(0.98, 0.98),
        const Offset(0.02, 0.98),
      ];
    });
  }

  void _selectFullDocument() {
    setState(() {
      _corners = [
        const Offset(0.0, 0.0),
        const Offset(1.0, 0.0),
        const Offset(1.0, 1.0),
        const Offset(0.0, 1.0),
      ];
    });
  }

  Future<void> _generatePreview() async {
    if (_bytes == null || _isProcessing) return;
    setState(() => _isProcessing = true);
    try {
      final resBytes = await compute(_perspectiveCropWorker, {
        'bytes': _bytes!,
        'turns': _quarterTurns,
        'corners': _corners.map((e) => [e.dx, e.dy]).toList(),
      });
      if (mounted) {
        setState(() {
          _previewBytes = resBytes ?? _bytes;
          _showPreview = true;
        });
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Future<void> _savePreviewAndClose() async {
    final resBytes = _previewBytes;
    if (resBytes == null) {
      Navigator.pop(context, widget.imagePathOrDataUrl);
      return;
    }
    String outPath;
    if (kIsWeb) {
      outPath = 'data:image/jpeg;base64,${base64Encode(resBytes)}';
    } else {
      final dir = await getTemporaryDirectory();
      final f = File(
          '${dir.path}/nqp_cnic_${DateTime.now().millisecondsSinceEpoch}.jpg');
      await f.writeAsBytes(resBytes, flush: true);
      outPath = f.path;
    }
    if (mounted) Navigator.pop(context, outPath);
  }

  @override
  Widget build(BuildContext context) {
    final bool isSwapped = _quarterTurns % 2 == 1;
    final int dispW = isSwapped ? _imgH : _imgW;
    final int dispH = isSwapped ? _imgW : _imgH;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Dialog(
        backgroundColor: const Color(0xFF0F172A),
        insetPadding: const EdgeInsets.all(10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: const BoxDecoration(
                color: AppColors.primaryEmerald,
                borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.document_scanner_rounded,
                      color: AppColors.goldHighlight, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _showPreview ? 'پری ویو (محفوظ کرنے سے پہلے چیک کریں)' : widget.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white, size: 20),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () => Navigator.pop(context, null),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              child: Text(
                _showPreview
                    ? 'اگر تصویر بالکل سیدھی اور صاف ہے تو "محفوظ کریں" دبائیں، ورنہ "واپس ایڈٹ" دبائیں:'
                    : 'دستاویز خودکار سلیکٹ کی گئی ہے؛ ضرورت ہو تو کونے ایڈجسٹ کریں اور "پری ویو دیکھیں" دبائیں:',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ),
            SizedBox(
              height: 340,
              child: _showPreview && _previewBytes != null
                  ? Padding(
                      padding: const EdgeInsets.all(10),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.black,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                              color: AppColors.goldHighlight, width: 1.5),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: InteractiveViewer(
                            minScale: 0.8,
                            maxScale: 3.5,
                            child: Image.memory(
                              _previewBytes!,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),
                    )
                  : (_bytes == null
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.goldHighlight,
                          ),
                        )
                      : LayoutBuilder(
                          builder: (context, constraints) {
                            final boxW = constraints.maxWidth - 20;
                            final boxH = constraints.maxHeight - 16;
                            final imgAspect = dispW / math.max(1, dispH);
                            final boxAspect = boxW / math.max(1, boxH);
                            double drawW, drawH;
                            if (imgAspect > boxAspect) {
                              drawW = boxW;
                              drawH = boxW / imgAspect;
                            } else {
                              drawH = boxH;
                              drawW = boxH * imgAspect;
                            }
                            final leftPad = (constraints.maxWidth - drawW) / 2;
                            final topPad = (constraints.maxHeight - drawH) / 2;

                            Offset toPx(Offset norm) => Offset(
                                  leftPad + norm.dx * drawW,
                                  topPad + norm.dy * drawH,
                                );

                            return Stack(
                              children: [
                                Positioned(
                                  left: leftPad,
                                  top: topPad,
                                  width: drawW,
                                  height: drawH,
                                  child: RotatedBox(
                                    quarterTurns: _quarterTurns,
                                    child: Image.memory(
                                      _bytes!,
                                      fit: BoxFit.fill,
                                      gaplessPlayback: true,
                                    ),
                                  ),
                                ),
                                Positioned.fill(
                                  child: IgnorePointer(
                                    child: CustomPaint(
                                      painter: _QuadPainter(
                                        _corners.map(toPx).toList(),
                                      ),
                                    ),
                                  ),
                                ),
                                ...List.generate(4, (i) {
                                  final p = toPx(_corners[i]);
                                  return Positioned(
                                    left: p.dx - 18,
                                    top: p.dy - 18,
                                    child: GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onPanUpdate: (d) {
                                        setState(() {
                                          final nx = ((_corners[i].dx * drawW +
                                                      d.delta.dx) /
                                                  drawW)
                                              .clamp(0.0, 1.0);
                                          final ny = ((_corners[i].dy * drawH +
                                                      d.delta.dy) /
                                                  drawH)
                                              .clamp(0.0, 1.0);
                                          _corners[i] = Offset(nx, ny);
                                        });
                                      },
                                      child: Container(
                                        width: 36,
                                        height: 36,
                                        alignment: Alignment.center,
                                        child: Container(
                                          width: 22,
                                          height: 22,
                                          decoration: BoxDecoration(
                                            color: AppColors.goldHighlight,
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: AppColors.primaryEmerald,
                                              width: 2.5,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                }),
                                if (_isProcessing)
                                  Container(
                                    color: Colors.black54,
                                    child: const Center(
                                      child: CircularProgressIndicator(
                                        color: AppColors.goldHighlight,
                                      ),
                                    ),
                                  ),
                              ],
                            );
                          },
                        )),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: _showPreview
                  ? Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () =>
                                setState(() => _showPreview = false),
                            icon: const Icon(Icons.edit_rounded,
                                color: AppColors.goldHighlight, size: 18),
                            label: const Text(
                              'واپس ایڈٹ',
                              style: TextStyle(
                                color: AppColors.goldHighlight,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(
                                  color: AppColors.goldHighlight),
                              padding: const EdgeInsets.symmetric(vertical: 11),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 2,
                          child: ElevatedButton.icon(
                            onPressed: _savePreviewAndClose,
                            icon: const Icon(Icons.check_circle_rounded,
                                size: 19),
                            label: const Text(
                              'محفوظ کریں',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryEmerald,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 11),
                            ),
                          ),
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        OutlinedButton(
                          onPressed: _isProcessing ? null : _rotate90Instant,
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(
                                color: AppColors.goldHighlight),
                            padding: const EdgeInsets.symmetric(
                                vertical: 11, horizontal: 10),
                          ),
                          child: const Icon(Icons.rotate_90_degrees_cw_rounded,
                              color: AppColors.goldHighlight, size: 20),
                        ),
                        const SizedBox(width: 6),
                        OutlinedButton(
                          onPressed: _isProcessing ? null : _runAutoDetect,
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.tealAccent),
                            padding: const EdgeInsets.symmetric(
                                vertical: 11, horizontal: 10),
                          ),
                          child: const Text(
                            'آٹو',
                            style: TextStyle(
                              color: Colors.tealAccent,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        OutlinedButton(
                          onPressed: _isProcessing ? null : _selectFullDocument,
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.white54),
                            padding: const EdgeInsets.symmetric(
                                vertical: 11, horizontal: 10),
                          ),
                          child: const Text(
                            'مکمل',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _isProcessing ? null : _generatePreview,
                            icon: const Icon(Icons.visibility_rounded,
                                size: 18),
                            label: const Text(
                              'پری ویو دیکھیں',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryEmerald,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 11),
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuadPainter extends CustomPainter {
  final List<Offset> pts;
  _QuadPainter(this.pts);

  @override
  void paint(Canvas canvas, Size size) {
    if (pts.length != 4) return;
    final path = Path()
      ..moveTo(pts[0].dx, pts[0].dy)
      ..lineTo(pts[1].dx, pts[1].dy)
      ..lineTo(pts[2].dx, pts[2].dy)
      ..lineTo(pts[3].dx, pts[3].dy)
      ..close();

    final fill = Paint()
      ..color = const Color(0xFFFFD54F).withValues(alpha: 0.14)
      ..style = PaintingStyle.fill;
    final stroke = Paint()
      ..color = const Color(0xFFFFD54F)
      ..strokeWidth = 2.6
      ..style = PaintingStyle.stroke;

    canvas.drawPath(path, fill);
    canvas.drawPath(path, stroke);
  }

  @override
  bool shouldRepaint(covariant _QuadPainter oldDelegate) => true;
}

List<List<double>> _detectDocumentCorners(img.Image src) {
  final small = src.width > 240 ? img.copyResize(src, width: 240) : src;
  final w = small.width;
  final h = small.height;

  // Estimate background color from outer border pixels (cloth, table, floor)
  double bgR = 0, bgG = 0, bgB = 0;
  int samples = 0;
  void addSample(int x, int y) {
    final p = small.getPixel(x, y);
    bgR += p.r;
    bgG += p.g;
    bgB += p.b;
    samples++;
  }

  for (int x = 0; x < w; x += 6) {
    addSample(x, 2);
    addSample(x, h - 3);
  }
  for (int y = 0; y < h; y += 6) {
    addSample(2, y);
    addSample(w - 3, y);
  }
  if (samples > 0) {
    bgR /= samples;
    bgG /= samples;
    bgB /= samples;
  }

  int minX = w, minY = h, maxX = 0, maxY = 0;
  int found = 0;
  const double threshold = 42.0;

  for (int y = 3; y < h - 3; y += 2) {
    for (int x = 3; x < w - 3; x += 2) {
      final p = small.getPixel(x, y);
      final dist = math.sqrt(
        math.pow(p.r - bgR, 2) +
            math.pow(p.g - bgG, 2) +
            math.pow(p.b - bgB, 2),
      );
      if (dist > threshold) {
        if (x < minX) minX = x;
        if (x > maxX) maxX = x;
        if (y < minY) minY = y;
        if (y > maxY) maxY = y;
        found++;
      }
    }
  }

  final totalGrid = (w ~/ 2) * (h ~/ 2);
  if (found < totalGrid * 0.08 || maxX <= minX + 10 || maxY <= minY + 10) {
    return [
      [0.02, 0.02],
      [0.98, 0.02],
      [0.98, 0.98],
      [0.02, 0.98],
    ];
  }

  final double padX = 0.015;
  final double padY = 0.015;
  final l = (minX / w - padX).clamp(0.0, 0.9);
  final r = (maxX / w + padX).clamp(0.1, 1.0);
  final t = (minY / h - padY).clamp(0.0, 0.9);
  final b = (maxY / h + padY).clamp(0.1, 1.0);

  return [
    [l, t],
    [r, t],
    [r, b],
    [l, b],
  ];
}

Map<String, dynamic>? _prepareAndAutoDetectWorker(Uint8List data) {
  final decoded = img.decodeImage(data);
  if (decoded == null) return null;
  final resized =
      decoded.width > 1200 ? img.copyResize(decoded, width: 1200) : decoded;
  final corners = _detectDocumentCorners(resized);
  return {
    'bytes': Uint8List.fromList(img.encodeJpg(resized, quality: 88)),
    'w': resized.width,
    'h': resized.height,
    'corners': corners,
  };
}

List<List<double>>? _autoDetectRotatedWorker(Map<String, dynamic> args) {
  final bytes = args['bytes'] as Uint8List;
  final turns = args['turns'] as int;
  var src = img.decodeImage(bytes);
  if (src == null) return null;
  if (turns != 0) src = img.copyRotate(src, angle: turns * 90);
  return _detectDocumentCorners(src);
}

Uint8List? _perspectiveCropWorker(Map<String, dynamic> args) {
  final bytes = args['bytes'] as Uint8List;
  final turns = args['turns'] as int;
  final rawCorners = (args['corners'] as List)
      .map((e) => [(e as List)[0] as double, e[1] as double])
      .toList();

  var src = img.decodeImage(bytes);
  if (src == null) return null;

  if (turns != 0) {
    src = img.copyRotate(src, angle: turns * 90);
  }

  final w = src.width;
  final h = src.height;
  double minX = 1.0, minY = 1.0, maxX = 0.0, maxY = 0.0;
  for (final pt in rawCorners) {
    if (pt[0] < minX) minX = pt[0];
    if (pt[0] > maxX) maxX = pt[0];
    if (pt[1] < minY) minY = pt[1];
    if (pt[1] > maxY) maxY = pt[1];
  }

  final x = (minX * w).round().clamp(0, w - 10);
  final y = (minY * h).round().clamp(0, h - 10);
  final cw = ((maxX - minX) * w).round().clamp(10, w - x);
  final ch = ((maxY - minY) * h).round().clamp(10, h - y);

  final dst = img.copyCrop(src, x: x, y: y, width: cw, height: ch);
  return Uint8List.fromList(img.encodeJpg(dst, quality: 88));
}