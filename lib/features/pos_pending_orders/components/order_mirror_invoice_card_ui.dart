import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../services/order_invoice_calculator_service.dart';
class OrderMirrorInvoiceCardUi extends StatelessWidget {
  final OrderInvoiceSummary invoice;
  final int advance;
  final int monthly;
  final int totalMonths;
  final String guaranteeText;
  const OrderMirrorInvoiceCardUi({
    super.key,
    required this.invoice,
    required this.advance,
    required this.monthly,
    required this.totalMonths,
    required this.guaranteeText,
  });
  Widget _formulaRow({
    required String label,
    required String value,
    String? hintFormula,
    Color? valueColor,
    bool isBold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: isBold ? 14 : 13,
                    fontWeight: isBold ? FontWeight.w900 : FontWeight.w700,
                    color: isBold ? AppColors.textDark : AppColors.textMuted,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                value,
                style: TextStyle(
                  fontSize: isBold ? 15 : 13.5,
                  fontWeight: FontWeight.w900,
                  color: valueColor ?? AppColors.textDark,
                ),
              ),
            ],
          ),
          if (hintFormula != null && hintFormula.isNotEmpty) ...[
            const SizedBox(height: 1.5),
            Text(
              hintFormula,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryEmerald,
              ),
            ),
          ],
        ],
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    final int qty = invoice.totalPieces;
    final String contractFormula = (qty > 1 && invoice.isUniformPackage)
        ? 'حساب: Rs. ${invoice.perPieceContractAmount} فی پیس × $qty پیس = Rs. ${invoice.totalContractAmount}'
        : (qty > 1
            ? 'حساب: مختلف مالیت کے $qty آئٹمز کا مجموعی اقساطی پیکج'
            : 'حساب: 1 پیس کا مکمل اقساطی معاہدہ پیکج');
    final String markupFormula = invoice.totalCashBase > 0
        ? 'حساب: کل معاہدہ (Rs. ${invoice.totalContractAmount}) - نقد مالیت (Rs. ${invoice.totalCashBase}) = Rs. ${invoice.installmentMarkupProfit}'
        : '';
    final String grandProfitFormula = invoice.hasPurchaseData
        ? 'تفصیل: نقد بیس منافع (Rs. ${invoice.totalCashProfit}) + اقساطی مارک اپ (Rs. ${invoice.installmentMarkupProfit}) = Rs. ${invoice.grandNetProfit}'
        : 'تفصیل: کل معاہدہ رقم (Rs. ${invoice.totalContractAmount}) - نقد مالیت (Rs. ${invoice.totalCashBase}) = Rs. ${invoice.grandNetProfit}';
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppColors.primaryEmerald, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  AppColors.primaryLight,
                  AppColors.primaryEmerald,
                  AppColors.deepForestEmerald,
                ],
                begin: Alignment.centerRight,
                end: Alignment.centerLeft,
              ),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.receipt_long_rounded,
                  color: AppColors.goldHighlight,
                  size: 20,
                ),
                const SizedBox(width: 6),
                const Expanded(
                  child: Text(
                    'آرڈر انوائس و منافع کا آئینہ',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ),
                if (invoice.combinedHashBadge.isNotEmpty)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.goldHighlight,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      invoice.combinedHashBadge,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textDark,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.warmSubtleSurface,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(8),
                topRight: Radius.circular(8),
              ),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: const Row(
              children: [
                Expanded(
                  flex: 4,
                  child: Text(
                    'آئٹم و تعداد',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      color: AppColors.textDark,
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    'نقد مالیت',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      color: AppColors.textDark,
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    'نقد منافع (بیس)',
                    textAlign: TextAlign.left,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      color: AppColors.primaryEmerald,
                    ),
                  ),
                ),
              ],
            ),
          ),
          ...invoice.lines.map((line) {
            final bool hasProfit = line.unitPurchasePrice > 0;
            final bool isProfitPositive = line.lineCashProfit >= 0;
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 7),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(
                  left: BorderSide(color: AppColors.borderLight),
                  right: BorderSide(color: AppColors.borderLight),
                  bottom: BorderSide(color: AppColors.borderLight),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    flex: 4,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            if (line.hashBadge.isNotEmpty) ...[
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 5, vertical: 1),
                                decoration: BoxDecoration(
                                  color: AppColors.warmTintEmerald,
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(
                                      color: AppColors.emeraldPillBorder),
                                ),
                                child: Text(
                                  line.hashBadge,
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.primaryEmerald,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                            ],
                            Expanded(
                              child: Text(
                                line.itemName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.textDark,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          hasProfit
                              ? '${line.quantity} × Rs. ${line.unitCashPrice} (خرید: ${line.unitPurchasePrice})'
                              : '${line.quantity} × Rs. ${line.unitCashPrice}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: Text(
                      'Rs. ${line.lineCashSubTotal}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textDark,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          hasProfit
                              ? '${isProfitPositive ? "+" : ""}Rs. ${line.lineCashProfit}'
                              : '—',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w900,
                            color: !hasProfit
                                ? AppColors.textMuted
                                : (isProfitPositive
                                    ? AppColors.successGreen
                                    : AppColors.errorRed),
                          ),
                        ),
                        if (hasProfit && line.quantity > 1)
                          Text(
                            '(Rs. ${line.unitCashProfit} فی پیس)',
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textMuted,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 7),
            decoration: BoxDecoration(
              color: AppColors.warmTintEmerald,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(8),
                bottomRight: Radius.circular(8),
              ),
              border: Border.all(color: AppColors.primaryEmerald, width: 1.2),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'کل ٹوٹل ($qty پیس)',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          color: AppColors.deepForestEmerald,
                        ),
                      ),
                      if (invoice.hasPurchaseData)
                        Text(
                          'کل خرید: Rs. ${invoice.totalPurchaseCost}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textMuted,
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    'Rs. ${invoice.totalCashBase}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w900,
                      color: AppColors.textDark,
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    invoice.hasPurchaseData
                        ? '${invoice.totalCashProfit >= 0 ? "+" : ""}Rs. ${invoice.totalCashProfit}'
                        : '—',
                    textAlign: TextAlign.left,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: !invoice.hasPurchaseData
                          ? AppColors.textMuted
                          : (invoice.totalCashProfit >= 0
                              ? AppColors.successGreen
                              : AppColors.errorRed),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 14, color: AppColors.borderLight),
          if (invoice.isUniformPackage && invoice.perPieceContractAmount > 0)
            _formulaRow(
              label: 'منتخب پیکج (فی پیس معاہدہ قیمت):',
              value: 'Rs. ${invoice.perPieceContractAmount} / پیس',
            ),
          _formulaRow(
            label: 'ٹوٹل معاہدہ رقم ($qty پیس):',
            value: 'Rs. ${invoice.totalContractAmount}',
            hintFormula: contractFormula,
            isBold: true,
          ),
          if (invoice.installmentMarkupProfit > 0)
            _formulaRow(
              label: 'اقساطی مارک اپ منافع (قسطوں کا اضافہ):',
              value: '+ Rs. ${invoice.installmentMarkupProfit}',
              hintFormula: markupFormula,
              valueColor: AppColors.primaryEmerald,
              isBold: true,
            ),
          _formulaRow(
            label: 'ایڈوانس وصولی (موقع پر):',
            value: 'Rs. $advance',
            valueColor: AppColors.successGreen,
          ),
          _formulaRow(
            label: 'ماہانہ قسط و ضمانت:',
            value: 'Rs. $monthly × $totalMonths ماہ ($guaranteeText)',
            valueColor: AppColors.textDark,
          ),
          const SizedBox(height: 7),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
            decoration: BoxDecoration(
              color: invoice.grandNetProfit >= 0
                  ? AppColors.warmTintEmerald
                  : const Color(0xFFFEF2F2),
              borderRadius: BorderRadius.circular(9),
              border: Border.all(
                color: invoice.grandNetProfit >= 0
                    ? AppColors.primaryEmerald
                    : AppColors.errorRed,
                width: 1.5,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      '💰 مجموعی خالص منافع:',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textDark,
                      ),
                    ),
                    Text(
                      'Rs. ${invoice.grandNetProfit}',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: invoice.grandNetProfit >= 0
                            ? AppColors.successGreen
                            : AppColors.errorRed,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  grandProfitFormula,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.deepForestEmerald,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}