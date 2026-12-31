import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

class StampEditingToolbarUi extends StatelessWidget {
  final VoidCallback onAlignRight;
  final VoidCallback onAlignCenter;
  final VoidCallback onAlignLeft;
  final VoidCallback onInsertBullet;
  final VoidCallback onToggleBold;
  final VoidCallback onToggleUnderline;

  const StampEditingToolbarUi({
    super.key,
    required this.onAlignRight,
    required this.onAlignCenter,
    required this.onAlignLeft,
    required this.onInsertBullet,
    required this.onToggleBold,
    required this.onToggleUnderline,
  });

  Widget _buildButton({
    required Widget child,
    required String tooltip,
    required VoidCallback onTap,
    Color? bgColor,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          margin: const EdgeInsets.symmetric(horizontal: 3),
          decoration: BoxDecoration(
            color: bgColor ?? Colors.grey.shade100,
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(6),
          ),
          child: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade300, width: 1),
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                'الائنمنٹ:',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black54),
              ),
            ),
            _buildButton(
              child: Icon(Icons.format_align_right, size: 19, color: Colors.blueGrey.shade800),
              tooltip: 'دائیں طرف (عام اردو)',
              onTap: onAlignRight,
            ),
            _buildButton(
              child: Icon(Icons.format_align_center, size: 19, color: Colors.blueGrey.shade800),
              tooltip: 'درمیان میں (سینٹر)',
              onTap: onAlignCenter,
            ),
            _buildButton(
              child: Icon(Icons.format_align_left, size: 19, color: Colors.blueGrey.shade800),
              tooltip: 'بائیں طرف (دستخط/تاریخ)',
              onTap: onAlignLeft,
            ),
            const SizedBox(width: 8),
            Container(height: 20, width: 1, color: Colors.grey.shade300),
            const SizedBox(width: 8),
            _buildButton(
              child: Icon(Icons.stars_rounded, size: 19, color: Colors.amber.shade900),
              tooltip: 'شرائط کیلئے سٹار بلٹ پوائنٹ (❖)',
              onTap: onInsertBullet,
            ),
            const SizedBox(width: 8),
            Container(height: 20, width: 1, color: Colors.grey.shade300),
            const SizedBox(width: 8),
            _buildButton(
              bgColor: const Color(0xFFE0F2F1),
              tooltip: 'منتخب تحریر یا ٹیگ کو بولڈ کریں (Bold)',
              onTap: onToggleBold,
              child: const Text(
                'B',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: AppColors.primaryEmerald,
                ),
              ),
            ),
            _buildButton(
              bgColor: const Color(0xFFE0F2F1),
              tooltip: 'منتخب تحریر یا ٹیگ کو انڈر لائن کریں (Underline)',
              onTap: onToggleUnderline,
              child: const Text(
                'U',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  decoration: TextDecoration.underline,
                  decorationThickness: 2.0,
                  color: AppColors.primaryEmerald,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
