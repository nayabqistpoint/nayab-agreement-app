import '../constants/box_names.dart';
import '../database/hive_box_manager.dart';

class ImageRotationService {
  static String normalizeUrl(String urlOrPath) {
    final clean = urlOrPath.trim();
    if (clean.isEmpty) return '';
    final noQuery = clean.split('?').first.split('#').first;
    return noQuery.replaceAll(RegExp(r'/upload/[a-zA-Z0-9_,:\-]+/'), '/upload/');
  }

  static String keyFor(String urlOrPath) {
    final norm = normalizeUrl(urlOrPath);
    if (norm.startsWith('data:image')) {
      final sample = norm.length > 120 ? norm.substring(norm.length - 120) : norm;
      return 'rot_b64_${sample.hashCode}';
    }
    return 'rot_${norm.hashCode}';
  }

  static int getTurns(String? urlOrPath) {
    final clean = urlOrPath?.trim() ?? '';
    if (clean.isEmpty || clean == 'null') return 0;
    try {
      final vault = HiveBoxManager.getBox(BoxNames.syncStatusBox);
      final val = vault.get(keyFor(clean));
      return ((val as num?)?.toInt() ?? 0) % 4;
    } catch (_) {
      return 0;
    }
  }

  static Future<int> rotateAndAutoSave(String? urlOrPath) async {
    final clean = urlOrPath?.trim() ?? '';
    if (clean.isEmpty || clean == 'null') return 0;
    final next = (getTurns(clean) + 1) % 4;
    try {
      final vault = HiveBoxManager.getBox(BoxNames.syncStatusBox);
      await vault.put(keyFor(clean), next);
    } catch (_) {}
    return next;
  }
}