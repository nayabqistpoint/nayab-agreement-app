class TemplateService {
  static final Map<String, String> defaultPresets = {
    'موبائل اقساط کا معاہدہ': '''نایاب قسط پوائنٹ حاصل پور
اقرار نامہ و معاہدہ بیع بالاقساط
منکہ {{کسٹمر کا نام}} ولد {{ولدیت}} قوم {{قومیت}} شناختی کارڈ نمبر {{شناختی کارڈ}} رہائشی {{مستقل پتہ}} موبائل نمبر {{رابطہ نمبر}} نے نایاب قسط پوائنٹ سے ایک عدد موبائل بمطابق تفصیل ذیل قسطوں پر خریدا ہے:
- موبائل کمپنی و ماڈل: {{موبائل ماڈل}}
- آئی ایم ای آئی نمبر: {{IMEI نمبر}}
- کل قیمت طے شدہ: {{ٹوٹل رقم}} روپے
- پیشگی ادائیگی (ایڈوانس): {{ایڈوانس رقم}} روپے
- ماہانہ قسط: {{ماہانہ قسط}} روپے
- اقساط کی کل مدت: {{مدت}}
مقررہ تاریخ سے پہلے ہر ماہ کی قسط ادا کرنے کا پابند رہوں گا/رہوں گی۔ بصورت دیگر کمپنی کو قانونی کارروائی کا حق حاصل ہوگا۔''',
    'بیان حلفی اقساط': '''حلف نامہ / بیان حلفی
میں مسمی {{کسٹمر کا نام}} ولد {{ولدیت}} ساکن {{مستقل پتہ}} شناختی کارڈ نمبر {{شناختی کارڈ}} کا رہائشی ہوں اور حلفاً بیان کرتا ہوں کہ:
1. میں نے نایاب قسط پوائنٹ سے {{موبائل ماڈل}} کل قیمت {{ٹوٹل رقم}} روپے میں خریدا ہے۔
2. میں ہر ماہ کی {{تاریخ ادائیگی}} کو ماہانہ قسط مبلغ {{ماہانہ قسط}} روپے بروقت ادا کرنے کا پابند رہوں گا۔
3. بقایا رقم کی مکمل ادائیگی تک موبائل سیٹ نایاب قسط پوائنٹ کی ملکیت تصور ہوگا۔
المحلف: {{کسٹمر کا نام}}'''
  };

  static Map<String, String> get presetTemplates => defaultPresets;

  static final RegExp _mathExprRegex = RegExp(r'^(.+?)\s*([\+\-\*\/×٭∗])\s*(\d+(?:\.\d+)?)$');

  static List<String> extractFields(String template) {
    if (template.isEmpty) return [];
    final regex = RegExp(r'\{\{([^{}]+?)\}\}');
    final matches = regex.allMatches(template);
    final Set<String> uniqueKeys = {};
    for (final m in matches) {
      final rawKey = m.group(1)!.trim();
      final mathMatch = _mathExprRegex.firstMatch(rawKey);
      final key = mathMatch != null ? mathMatch.group(1)!.trim() : rawKey;
      if (key.isNotEmpty) {
        uniqueKeys.add(key);
      }
    }
    return uniqueKeys.toList();
  }

  static String replaceTags(String template, Map<String, String> values) {
    if (template.isEmpty) return '';
    final tagRegex = RegExp(r'\{\{([^{}]+?)\}\}');
    final replaced = template.replaceAllMapped(tagRegex, (match) {
      final rawKey = match.group(1)!.trim();
      if (rawKey == 'آج کی تاریخ' || rawKey == 'تاریخِ تحریر') {
        final now = DateTime.now();
        final dd = now.day.toString().padLeft(2, '0');
        final mm = now.month.toString().padLeft(2, '0');
        return '\u2066$dd-$mm-${now.year}\u2069';
      }
      final mathMatch = _mathExprRegex.firstMatch(rawKey);
      if (mathMatch != null) {
        final baseKey = mathMatch.group(1)!.trim();
        final op = mathMatch.group(2)!;
        final operand = double.tryParse(mathMatch.group(3)!) ?? 0;
        final rawVal = values[baseKey]?.replaceAll(',', '').trim() ?? '';
        final numVal = double.tryParse(rawVal);
        if (numVal == null) return ' __________ ';
        double result = numVal;
        switch (op) {
          case '+':
            result = numVal + operand;
            break;
          case '-':
            result = numVal - operand;
            break;
          case '*':
          case '×':
          case '٭':
          case '∗':
            result = numVal * operand;
            break;
          case '/':
            if (operand != 0) result = numVal / operand;
            break;
        }
        final formatted = result == result.roundToDouble()
            ? result.round().toString()
            : result.toStringAsFixed(2);
        return ' $formatted ';
      }
      final val = values[rawKey]?.trim() ?? '';
      if (val.isEmpty) return ' __________ ';
      return ' $val ';
    });
    return replaced.replaceAll(RegExp(r'[^\S\r\n\u2003]{2,}'), ' ');
  }
}
