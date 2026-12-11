import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../tv_remote_controller.dart';

class TvGeneralAndAdConfigUi extends StatelessWidget {
  final TvRemoteController controller;
  const TvGeneralAndAdConfigUi({super.key, required this.controller});

  InputDecoration _dec(String label, IconData icon) {
    return InputDecoration(
      isDense: true,
      labelText: label,
      labelStyle: const TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w900,
        color: AppColors.textDark,
      ),
      prefixIcon: Icon(icon, color: AppColors.primaryEmerald, size: 20),
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      filled: true,
      fillColor: Colors.white,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isAdActive = controller.forceFullscreenAd;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.cardSurface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.emeraldPillBorder, width: 1.3),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Row(
                children: [
                  Icon(Icons.tv_rounded,
                      color: AppColors.primaryEmerald, size: 21),
                  SizedBox(width: 6),
                  Text(
                    'بنیادی شو روم ڈسپلے و ٹائمنگ کنٹرول:',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      color: AppColors.primaryEmerald,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller.slideSecondsCtrl,
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.left,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w900),
                      decoration: _dec('سلائیڈ وقفہ (سیکنڈ)', Icons.timer_outlined),
                    ),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: TextField(
                      controller: controller.shopPhoneCtrl,
                      keyboardType: TextInputType.phone,
                      textAlign: TextAlign.left,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w900),
                      decoration: _dec('TV ہیڈر فون نمبر', Icons.phone_outlined),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 9),
              TextField(
                controller: controller.countdownLabelCtrl,
                textAlign: TextAlign.right,
                style:
                    const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w900),
                decoration:
                    _dec('آفر کاؤنٹ ڈاؤن پٹی کا عنوان', Icons.local_offer_outlined),
              ),
              const Divider(height: 14),
              const Text(
                '📐 پیکجز کی ترتیب اور اسکرول رفتار کا طریقہ:',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w900,
                  color: AppColors.primaryEmerald,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(
                        child: Text('⬆️ صعودی (6 تا 12 ماہ)',
                            style: TextStyle(
                                fontSize: 12.5, fontWeight: FontWeight.w900)),
                      ),
                      selected: !controller.sortDescending,
                      selectedColor: AppColors.primaryEmerald,
                      labelStyle: TextStyle(
                          color: !controller.sortDescending
                              ? Colors.white
                              : AppColors.textDark),
                      onSelected: (_) => controller.setSortDescending(false),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(
                        child: Text('⬇️ نزولی (12 تا 6 ماہ)',
                            style: TextStyle(
                                fontSize: 12.5, fontWeight: FontWeight.w900)),
                      ),
                      selected: controller.sortDescending,
                      selectedColor: AppColors.primaryEmerald,
                      labelStyle: TextStyle(
                          color: controller.sortDescending
                              ? Colors.white
                              : AppColors.textDark),
                      onSelected: (_) => controller.setSortDescending(true),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(
                        child: Text('📜 آخری پیکیج تک پورا اسکرول',
                            style: TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w900)),
                      ),
                      selected: controller.waitFullScroll,
                      selectedColor: AppColors.primaryEmerald,
                      labelStyle: TextStyle(
                          color: controller.waitFullScroll
                              ? Colors.white
                              : AppColors.textDark),
                      onSelected: (_) => controller.setWaitFullScroll(true),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(
                        child: Text('⏱️ مقررہ سیکنڈز بعد تبدیلی',
                            style: TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w900)),
                      ),
                      selected: !controller.waitFullScroll,
                      selectedColor: AppColors.primaryEmerald,
                      labelStyle: TextStyle(
                          color: !controller.waitFullScroll
                              ? Colors.white
                              : AppColors.textDark),
                      onSelected: (_) => controller.setWaitFullScroll(false),
                    ),
                  ),
                ],
              ),
              const Divider(height: 14),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                title: const Text(
                  '📊 بجٹ فائنڈر چارٹ (Category A, B, C) خودکار دکھائیں',
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w900),
                ),
                subtitle: const Text(
                  'ہر دو ماڈلز کے بعد ماہانہ قسط کے حساب سے 3 کیٹیگریز دکھائے گا',
                  style: TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                ),
                value: controller.enableBudgetFinder,
                activeTrackColor: AppColors.primaryEmerald,
                onChanged: controller.setEnableBudgetFinder,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                title: const Text(
                  '🔊 خودکار اردو وائس اعلانات (Voice TTS) آن رکھیں',
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w900),
                ),
                subtitle: const Text(
                  'LED اسکرین سے گاہکوں کے لیے خوش آمدید اور آفرز کی آواز چلے گی',
                  style: TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                ),
                value: controller.enableVoiceTts,
                activeTrackColor: AppColors.primaryEmerald,
                onChanged: controller.setEnableVoiceTts,
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: isAdActive
                ? const Color(0xFFFEF2F2)
                : const Color(0xFFFFFBEB),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isAdActive ? AppColors.errorRed : Colors.amber.shade700,
              width: 1.5,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.campaign_rounded,
                    color:
                        isAdActive ? AppColors.errorRed : Colors.amber.shade900,
                    size: 22,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'فل اسکرین کمرشل اشتہار (Special Offer Break):',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w900,
                        color: isAdActive
                            ? AppColors.errorRed
                            : Colors.amber.shade900,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ElevatedButton.icon(
                onPressed: () =>
                    controller.toggleForceFullscreenAdNow(!isAdActive),
                icon: Icon(
                  isAdActive
                      ? Icons.stop_circle_rounded
                      : Icons.play_circle_fill_rounded,
                  size: 21,
                ),
                label: Text(
                  isAdActive
                      ? '🛑 لائیو اشتہار بند کریں (واپس نارمل TV اسکرین)'
                      : '⚡ ابھی TV پر فل اسکرین اشتہار چلائیں (Live Override)',
                  style: const TextStyle(
                      fontSize: 13.5, fontWeight: FontWeight.w900),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      isAdActive ? AppColors.errorRed : AppColors.primaryEmerald,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9)),
                ),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                title: const Text(
                  'ہر 5 ماڈلز کے بعد خودکار 8 سیکنڈ اشتہاری وقفہ چلائیں',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900),
                ),
                value: controller.enableAutoAdBreak,
                activeTrackColor: AppColors.primaryEmerald,
                onChanged: controller.setEnableAutoAdBreak,
              ),
              const SizedBox(height: 6),
              TextField(
                controller: controller.adTitleCtrl,
                maxLines: 2,
                textAlign: TextAlign.right,
                style:
                    const TextStyle(fontSize: 14, fontWeight: FontWeight.w900),
                decoration:
                    _dec('فل اسکرین اشتہار کی بڑی سرخی', Icons.title_rounded),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: controller.adSubtitleCtrl,
                maxLines: 2,
                textAlign: TextAlign.right,
                style:
                    const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
                decoration: _dec(
                    'فل اسکرین اشتہار کی ذیلی تفصیل', Icons.subtitles_outlined),
              ),
            ],
          ),
        ),
      ],
    );
  }
}