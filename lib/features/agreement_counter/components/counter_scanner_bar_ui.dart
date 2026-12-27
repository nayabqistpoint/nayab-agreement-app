import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class CounterScannerBarUi extends StatelessWidget {
  final VoidCallback onScanCnic;
  final VoidCallback onAddAttachment;
  final int attachmentCount;
  final VoidCallback? onClearAttachments;

  const CounterScannerBarUi({
    super.key,
    required this.onScanCnic,
    required this.onAddAttachment,
    this.attachmentCount = 0,
    this.onClearAttachments,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: onScanCnic,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFCBD5E1)),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.badge_outlined, size: 17, color: AppColors.primaryEmerald),
                    SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'شناختی کارڈ اسکین',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: InkWell(
              onTap: onAddAttachment,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 8),
                decoration: BoxDecoration(
                  color: attachmentCount > 0 ? AppColors.warmTintEmerald : const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: attachmentCount > 0 ? AppColors.primaryEmerald : Colors.amber.shade700,
                    width: attachmentCount > 0 ? 1.4 : 1.0,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.add_photo_alternate_outlined,
                      size: 17,
                      color: attachmentCount > 0 ? AppColors.primaryEmerald : Colors.amber.shade900,
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        attachmentCount > 0 ? 'ثبوت / منسلک ($attachmentCount) +' : '+ ثبوت / اسکرین شاٹ',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: attachmentCount > 0 ? AppColors.primaryEmerald : Colors.amber.shade900,
                        ),
                      ),
                    ),
                    if (attachmentCount > 0 && onClearAttachments != null) ...[
                      const SizedBox(width: 4),
                      GestureDetector(
                        onTap: onClearAttachments,
                        child: Icon(Icons.close_rounded, size: 15, color: Colors.red.shade700),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}