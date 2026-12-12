import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ShowroomTvMasterControlPanel extends StatefulWidget {
  const ShowroomTvMasterControlPanel({super.key});

  @override
  State<ShowroomTvMasterControlPanel> createState() =>
      _ShowroomTvMasterControlPanelState();
}

class _ShowroomTvMasterControlPanelState
    extends State<ShowroomTvMasterControlPanel> {
  final _docRef = FirebaseFirestore.instance
      .collection('showroom_tv_config')
      .doc('live_settings');

  // UI & Layout Controls
  double _tvOverscanPadding = 12.0;
  double _cardSpacing = 5.0;
  double _fontScale = 1.0;
  double _leftPanelRatio = 0.27;
  String _animationStyle = '3d_zoom';

  // Video Ad Controls
  bool _enableVideoAd = false;
  final TextEditingController _videoUrlCtrl = TextEditingController();
  int _adIntervalSeconds = 120;

  // MP3 Audio Controls
  bool _mp3Enabled = false;
  final TextEditingController _mp3UrlCtrl = TextEditingController();
  int _mp3IntervalSeconds = 240;

  // Urdu TTS Robot Controls
  bool _ttsEnabled = true;
  final TextEditingController _ttsTextCtrl = TextEditingController(
    text:
        'نایاب قسط پوائنٹ حاصل پور میں خوش آمدید! اب صرف اصل شناختی کارڈ اور ایک ضامن پر فوری موبائل حاصل کریں۔',
  );
  int _ttsIntervalSeconds = 180;

  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadConfig();
  }

  Future<void> _loadConfig() async {
    try {
      final snap = await _docRef.get();
      if (snap.exists && snap.data() != null) {
        final d = snap.data()!;
        setState(() {
          _tvOverscanPadding = (d['tvOverscanPadding'] ?? 12.0).toDouble();
          _cardSpacing = (d['cardSpacing'] ?? 5.0).toDouble();
          _fontScale = (d['fontScale'] ?? 1.0).toDouble();
          _leftPanelRatio = (d['leftPanelRatio'] ?? 0.27).toDouble();
          _animationStyle = (d['animationStyle'] ?? '3d_zoom').toString();

          _enableVideoAd = d['enableVideoAd'] ?? false;
          _videoUrlCtrl.text = (d['videoUrl'] ?? '').toString();
          _adIntervalSeconds = (d['adIntervalSeconds'] ?? 120) as int;

          _mp3Enabled = d['mp3Enabled'] ?? false;
          _mp3UrlCtrl.text = (d['mp3Url'] ?? '').toString();
          _mp3IntervalSeconds = (d['mp3IntervalSeconds'] ?? 240) as int;

          _ttsEnabled = d['ttsEnabled'] ?? true;
          if ((d['ttsText'] ?? '').toString().isNotEmpty) {
            _ttsTextCtrl.text = d['ttsText'].toString();
          }
          _ttsIntervalSeconds = (d['ttsIntervalSeconds'] ?? 180) as int;
        });
      }
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _saveConfig({bool triggerSpeakNow = false}) async {
    setState(() => _saving = true);
    try {
      final payload = <String, dynamic>{
        'tvOverscanPadding': _tvOverscanPadding,
        'cardSpacing': _cardSpacing,
        'fontScale': _fontScale,
        'leftPanelRatio': _leftPanelRatio,
        'animationStyle': _animationStyle,
        'enableVideoAd': _enableVideoAd,
        'videoUrl': _videoUrlCtrl.text.trim(),
        'adIntervalSeconds': _adIntervalSeconds,
        'mp3Enabled': _mp3Enabled,
        'mp3Url': _mp3UrlCtrl.text.trim(),
        'mp3IntervalSeconds': _mp3IntervalSeconds,
        'ttsEnabled': _ttsEnabled,
        'ttsText': _ttsTextCtrl.text.trim(),
        'ttsIntervalSeconds': _ttsIntervalSeconds,
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (triggerSpeakNow) {
        payload['speakNowTrigger'] =
            DateTime.now().millisecondsSinceEpoch.toString();
      }
      await _docRef.set(payload, SetOptions(merge: true));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFF065F46),
            content: Text(
              triggerSpeakNow
                  ? '✅ پیغام محفوظ ہو گیا اور ایل ای ڈی روبوٹ کو بولنے کا سگنل بھیج دیا گیا!'
                  : '✅ شو روم ایل ای ڈی کی تمام سیٹنگز لائیو اپڈیٹ ہو گئیں!',
              style: const TextStyle(fontFamily: 'JameelNoori', fontSize: 18),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خرابی: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _videoUrlCtrl.dispose();
    _mp3UrlCtrl.dispose();
    _ttsTextCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Directionality(
      textDirection: TextDirection.rtl,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildSectionCard(
              title: '1. ایل ای ڈی اسکرین لے آؤٹ اور اینیمیشن کنٹرول',
              icon: Icons.tv_rounded,
              color: const Color(0xFF065F46),
              children: [
                _buildSliderRow(
                  label: 'TV کناروں کا محفوظ مارجن (Overscan): ${_tvOverscanPadding.toInt()} px',
                  value: _tvOverscanPadding,
                  min: 0,
                  max: 32,
                  onChanged: (v) => setState(() => _tvOverscanPadding = v),
                ),
                _buildSliderRow(
                  label: 'کارڈز کے درمیان فاصلہ (Compactness): ${_cardSpacing.toStringAsFixed(1)} px',
                  value: _cardSpacing,
                  min: 2,
                  max: 14,
                  onChanged: (v) => setState(() => _cardSpacing = v),
                ),
                _buildSliderRow(
                  label: 'فونٹ سائز اسکیل: ${(_fontScale * 100).toInt()}%',
                  value: _fontScale,
                  min: 0.85,
                  max: 1.25,
                  onChanged: (v) => setState(() => _fontScale = v),
                ),
                _buildSliderRow(
                  label: 'موبائل تصویر باکس کی چوڑائی: ${(_leftPanelRatio * 100).toInt()}%',
                  value: _leftPanelRatio,
                  min: 0.22,
                  max: 0.35,
                  onChanged: (v) => setState(() => _leftPanelRatio = v),
                ),
                const SizedBox(height: 8),
                const Text(
                  'موبائل تصویر کی اینیمیشن کا انداز:',
                  style: TextStyle(fontFamily: 'JameelNoori', fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: '3d_zoom', label: Text('3D جھکاؤ + زوم')),
                    ButtonSegment(value: 'fade', label: Text('نرم سلائیڈ')),
                    ButtonSegment(value: 'static', label: Text('ساکت')),
                  ],
                  selected: {_animationStyle},
                  onSelectionChanged: (s) => setState(() => _animationStyle = s.first),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildSectionCard(
              title: '2. کمرشل ویڈیو اشتہار (موبائل باکس میں وقفے سے چلے گی)',
              icon: Icons.movie_filter_rounded,
              color: const Color(0xFF1E3A8A),
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('کمرشل ویڈیو ایڈ بریک آن کریں',
                      style: TextStyle(fontFamily: 'JameelNoori', fontSize: 19)),
                  value: _enableVideoAd,
                  onChanged: (v) => setState(() => _enableVideoAd = v),
                ),
                TextField(
                  controller: _videoUrlCtrl,
                  textDirection: TextDirection.ltr,
                  decoration: const InputDecoration(
                    labelText: 'ویڈیو فائل کا براہِ راست لنک (MP4 URL)',
                    hintText: 'https://res.cloudinary.com/.../ad.mp4',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                _buildSliderRow(
                  label: 'ہر کتنے سیکنڈ بعد ویڈیو چلے: $_adIntervalSeconds سیکنڈ',
                  value: _adIntervalSeconds.toDouble(),
                  min: 45,
                  max: 600,
                  onChanged: (v) => setState(() => _adIntervalSeconds = v.toInt()),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildSectionCard(
              title: '3. MP3 آڈیو اشتہار / بیک گراؤنڈ کلپس',
              icon: Icons.audiotrack_rounded,
              color: const Color(0xFF7C2D12),
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('MP3 آڈیو کلپ آن کریں',
                      style: TextStyle(fontFamily: 'JameelNoori', fontSize: 19)),
                  value: _mp3Enabled,
                  onChanged: (v) => setState(() => _mp3Enabled = v),
                ),
                TextField(
                  controller: _mp3UrlCtrl,
                  textDirection: TextDirection.ltr,
                  decoration: const InputDecoration(
                    labelText: 'MP3 آڈیو فائل کا براہِ راست لنک (MP3 URL)',
                    hintText: 'https://res.cloudinary.com/.../promo.mp3',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                _buildSliderRow(
                  label: 'ہر کتنے سیکنڈ بعد MP3 بجے: $_mp3IntervalSeconds سیکنڈ',
                  value: _mp3IntervalSeconds.toDouble(),
                  min: 60,
                  max: 900,
                  onChanged: (v) => setState(() => _mp3IntervalSeconds = v.toInt()),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildSectionCard(
              title: '4. بولنے والا اردو روبوٹ (Text-to-Speech اعلانات)',
              icon: Icons.record_voice_over_rounded,
              color: const Color(0xFF581C87),
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('خودکار اردو روبوٹ اعلان آن کریں',
                      style: TextStyle(fontFamily: 'JameelNoori', fontSize: 19)),
                  value: _ttsEnabled,
                  onChanged: (v) => setState(() => _ttsEnabled = v),
                ),
                TextField(
                  controller: _ttsTextCtrl,
                  maxLines: 3,
                  style: const TextStyle(fontFamily: 'JameelNoori', fontSize: 20),
                  decoration: const InputDecoration(
                    labelText: 'روبوٹ سے پڑھوانے کے لیے اردو تحریر لکھیں',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                _buildSliderRow(
                  label: 'ہر کتنے سیکنڈ بعد روبوٹ بولے: $_ttsIntervalSeconds سیکنڈ',
                  value: _ttsIntervalSeconds.toDouble(),
                  min: 45,
                  max: 600,
                  onChanged: (v) => setState(() => _ttsIntervalSeconds = v.toInt()),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: _saving ? null : () => _saveConfig(triggerSpeakNow: true),
                  icon: const Icon(Icons.campaign_rounded),
                  label: const Text(
                    'ابھی ایل ای ڈی پر یہ پیغام بلوائیں (Speak Now)',
                    style: TextStyle(fontFamily: 'JameelNoori', fontSize: 19),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF065F46),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: _saving ? null : () => _saveConfig(),
              icon: const Icon(Icons.cloud_upload_rounded),
              label: Text(
                _saving ? 'محفوظ ہو رہا ہے...' : 'تمام تبدیلیاں محفوظ کریں اور ایل ای ڈی پر بھیجیں',
                style: const TextStyle(fontFamily: 'JameelNoori', fontSize: 21),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required Color color,
    required List<Widget> children,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon, color: color),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontFamily: 'JameelNoori',
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildSliderRow({
    required String label,
    required double value,
    required double min,
    required double max,
    required ValueChanged<double> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontFamily: 'JameelNoori', fontSize: 18)),
        Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          onChanged: onChanged,
        ),
      ],
    );
  }
}