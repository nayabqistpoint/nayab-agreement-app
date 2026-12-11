import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

class StudioPhotoCleanerService {
  static Future<String?> cleanBackgroundToWhite(String pathOrDataUrl) async {
    try {
      Uint8List rawBytes;
      if (pathOrDataUrl.startsWith('data:image')) {
        final idx = pathOrDataUrl.indexOf(',');
        if (idx == -1) return null;
        rawBytes = base64Decode(pathOrDataUrl.substring(idx + 1));
      } else {
        rawBytes = await XFile(pathOrDataUrl).readAsBytes();
      }
      final cleanedBytes = await compute(_floodFillCleanWorker, rawBytes);
      if (cleanedBytes == null) return null;

      if (kIsWeb) {
        return 'data:image/jpeg;base64,${base64Encode(cleanedBytes)}';
      } else {
        final dir = await getTemporaryDirectory();
        final outFile = File(
            '${dir.path}/nqp_studio_${DateTime.now().millisecondsSinceEpoch}.jpg');
        await outFile.writeAsBytes(cleanedBytes, flush: true);
        return outFile.path;
      }
    } catch (_) {
      return null;
    }
  }

  static Uint8List? _floodFillCleanWorker(Uint8List bytes) {
    final decoded = img.decodeImage(bytes);
    if (decoded == null) return null;
    final src = decoded.width > 1200
        ? img.copyResize(decoded, width: 1200)
        : decoded;
    final int w = src.width;
    final int h = src.height;
    if (w < 20 || h < 20) return null;

    // چاروں کونوں سے بیک گراؤنڈ (ٹیبل/ہاتھ/دیوار) کا اوسط رنگ معلوم کریں
    final corners = [
      src.getPixel(2, 2),
      src.getPixel(w - 3, 2),
      src.getPixel(2, h - 3),
      src.getPixel(w - 3, h - 3),
    ];
    double bgR = 0, bgG = 0, bgB = 0;
    for (final p in corners) {
      bgR += p.r;
      bgG += p.g;
      bgB += p.b;
    }
    bgR /= 4;
    bgG /= 4;
    bgB /= 4;

    final visited = Uint8List(w * h);
    final queue = <int>[];

    void tryEnqueue(int x, int y) {
      if (x < 0 || x >= w || y < 0 || y >= h) return;
      final idx = y * w + x;
      if (visited[idx] == 1) return;
      final p = src.getPixel(x, y);
      final dist = math.sqrt(
        math.pow(p.r - bgR, 2) +
            math.pow(p.g - bgG, 2) +
            math.pow(p.b - bgB, 2),
      );
      if (dist < 58.0) {
        visited[idx] = 1;
        queue.add(idx);
      }
    }

    for (int x = 0; x < w; x++) {
      tryEnqueue(x, 0);
      tryEnqueue(x, h - 1);
    }
    for (int y = 0; y < h; y++) {
      tryEnqueue(0, y);
      tryEnqueue(w - 1, y);
    }

    int head = 0;
    while (head < queue.length) {
      final curr = queue[head++];
      final cx = curr % w;
      final cy = curr ~/ w;
      src.setPixelRgba(cx, cy, 255, 255, 255, 255);
      tryEnqueue(cx + 1, cy);
      tryEnqueue(cx - 1, cy);
      tryEnqueue(cx, cy + 1);
      tryEnqueue(cx, cy - 1);
    }

    return Uint8List.fromList(img.encodeJpg(src, quality: 88));
  }
}