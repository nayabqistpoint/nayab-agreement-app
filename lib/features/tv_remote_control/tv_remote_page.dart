import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import 'components/tv_general_and_ad_config_ui.dart';
import 'components/tv_stock_visibility_config_ui.dart';
import 'components/tv_voice_and_ticker_config_ui.dart';
import 'tv_remote_controller.dart';

class TvRemotePage extends StatefulWidget {
  const TvRemotePage({super.key});

  @override
  State<TvRemotePage> createState() => _TvRemotePageState();
}

class _TvRemotePageState extends State<TvRemotePage> {
  late final TvRemoteController _controller;

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    _controller = TvRemoteController();
    _controller.addListener(_onControllerChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChanged);
    _controller.dispose();
    super.dispose();
  }

  Widget _buildTabPill(int idx, String label, IconData icon) {
    final bool isSelected = _controller.selectedTabIndex == idx;
    return Expanded(
      child: GestureDetector(
        onTap: () => _controller.setTab(idx),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primaryEmerald
                : AppColors.warmSubtleSurface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color:
                  isSelected ? AppColors.primaryEmerald : AppColors.borderLight,
              width: 1.4,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 17,
                color: isSelected ? Colors.white : AppColors.textDark,
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: isSelected ? Colors.white : AppColors.textDark,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.backgroundLight,
        appBar: AppBar(
          toolbarHeight: 60,
          title: const Text(
            '📺 شو روم LED TV ریموٹ کنٹرول',
            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18.5),
          ),
          backgroundColor: AppColors.primaryEmerald,
          foregroundColor: Colors.white,
        ),
        body: _controller.isLoading
            ? const Center(
                child: CircularProgressIndicator(
                    color: AppColors.primaryEmerald),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(7, 9, 7, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        _buildTabPill(
                            0, 'ڈسپلے و اشتہار', Icons.tv_rounded),
                        const SizedBox(width: 6),
                        _buildTabPill(
                            1, 'وائس و پٹیاں', Icons.campaign_rounded),
                        const SizedBox(width: 6),
                        _buildTabPill(
                            2, 'TV اسٹاک لسٹ', Icons.smartphone_rounded),
                      ],
                    ),
                    const SizedBox(height: 10),
                    if (_controller.selectedTabIndex == 0)
                      TvGeneralAndAdConfigUi(controller: _controller)
                    else if (_controller.selectedTabIndex == 1)
                      TvVoiceAndTickerConfigUi(controller: _controller)
                    else
                      TvStockVisibilityConfigUi(controller: _controller),
                    if (_controller.statusMessage != null) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: _controller.isStatusError
                              ? const Color(0xFFFEF2F2)
                              : AppColors.warmTintEmerald,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: _controller.isStatusError
                                ? AppColors.errorRed
                                : AppColors.primaryEmerald,
                          ),
                        ),
                        child: Text(
                          _controller.statusMessage!,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w900,
                            color: _controller.isStatusError
                                ? AppColors.errorRed
                                : AppColors.primaryEmerald,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
        bottomNavigationBar: Container(
          padding: const EdgeInsets.fromLTRB(8, 7, 8, 9),
          decoration: const BoxDecoration(
            color: AppColors.cardSurface,
            border: Border(
              top: BorderSide(color: AppColors.borderLight, width: 1.2),
            ),
          ),
          child: SafeArea(
            top: false,
            child: ElevatedButton.icon(
              onPressed: _controller.isSaving
                  ? null
                  : _controller.saveAllTvSettings,
              icon: const Icon(Icons.cloud_upload_rounded, size: 21),
              label: Text(
                _controller.isSaving
                    ? 'TV پر بھیجا جا رہا ہے...'
                    : 'تمام سیٹنگز محفوظ کریں اور LED TV پر لائیو کریں',
                style:
                    const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w900),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryEmerald,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}