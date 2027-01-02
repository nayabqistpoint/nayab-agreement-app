import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../constants/app_colors.dart';

class ClickablePhoneLinkUi extends StatelessWidget {
  final String phone;
  final String? prefixLabel;
  final double fontSize;
  final Color? color;
  final FontWeight fontWeight;

  const ClickablePhoneLinkUi({
    super.key,
    required this.phone,
    this.prefixLabel,
    this.fontSize = 13.5,
    this.color,
    this.fontWeight = FontWeight.w900,
  });

  String _cleanDialNumber(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9+]'), '');
    if (digits.startsWith('+92')) return '0${digits.substring(3)}';
    if (digits.startsWith('92') && digits.length >= 12) {
      return '0${digits.substring(2)}';
    }
    return digits;
  }

  Future<void> _launchDialer(BuildContext context, String rawPhone) async {
    final dialNum = _cleanDialNumber(rawPhone);
    if (dialNum.isEmpty) return;
    final uri = Uri(scheme: 'tel', path: dialNum);
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('ڈائلر کھولنے میں مسئلہ پیش آیا: $dialNum'),
          backgroundColor: AppColors.errorRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final trimmed = phone.trim();
    if (trimmed.isEmpty || trimmed == 'null') return const SizedBox.shrink();
    final effectiveColor = color ?? AppColors.primaryEmerald;
    final label = (prefixLabel != null && prefixLabel!.isNotEmpty)
        ? '$prefixLabel $trimmed'
        : trimmed;
    return InkWell(
      onTap: () => _launchDialer(context, trimmed),
      borderRadius: BorderRadius.circular(5),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.call_rounded, size: fontSize + 1.5, color: effectiveColor),
            const SizedBox(width: 3),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: fontSize,
                  fontWeight: fontWeight,
                  color: effectiveColor,
                  decoration: TextDecoration.underline,
                  decorationColor: effectiveColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
