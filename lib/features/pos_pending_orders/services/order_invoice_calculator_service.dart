import '../../../core/constants/box_names.dart';
import '../../../core/database/hive_box_manager.dart';
import 'pos_pending_orders_service.dart';
class OrderInvoiceLine {
  final String itemName;
  final String hashBadge;
  final int quantity;
  final int unitCashPrice;
  final int lineCashSubTotal;
  final int unitPurchasePrice;
  final int unitCashProfit;
  final int lineCashProfit;
  const OrderInvoiceLine({
    required this.itemName,
    required this.hashBadge,
    required this.quantity,
    required this.unitCashPrice,
    required this.lineCashSubTotal,
    required this.unitPurchasePrice,
    required this.unitCashProfit,
    required this.lineCashProfit,
  });
}
class OrderInvoiceSummary {
  final String combinedHashBadge;
  final List<OrderInvoiceLine> lines;
  final int totalPieces;
  final int totalCashBase;
  final int totalPurchaseCost;
  final int totalCashProfit;
  final int perPieceContractAmount;
  final bool isUniformPackage;
  final int installmentMarkupProfit;
  final int totalContractAmount;
  final int grandNetProfit;
  final bool hasPurchaseData;
  const OrderInvoiceSummary({
    required this.combinedHashBadge,
    required this.lines,
    required this.totalPieces,
    required this.totalCashBase,
    required this.totalPurchaseCost,
    required this.totalCashProfit,
    required this.perPieceContractAmount,
    required this.isUniformPackage,
    required this.installmentMarkupProfit,
    required this.totalContractAmount,
    required this.grandNetProfit,
    required this.hasPurchaseData,
  });
}
class OrderInvoiceCalculatorService {
  static String formatHashBadge(List<String> stockIds) {
    final clean = stockIds
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty && e != 'null' && e != 'MULTI_CART')
        .toList();
    if (clean.isEmpty) return '';
    final nums = clean.map((id) {
      final m = RegExp(r'(\d+)').firstMatch(id);
      if (m != null) {
        final v = int.tryParse(m.group(1) ?? '');
        if (v != null) return '#$v';
      }
      return '#$id';
    }).toList();
    return nums.join(', ');
  }
  static PosOrderRecord? _findStockById(String id) {
    final clean = id.trim();
    if (clean.isEmpty || clean == 'null' || clean == 'MULTI_CART') return null;
    try {
      final box = HiveBoxManager.getBox(BoxNames.stockBox);
      final direct = box.get(clean);
      if (direct is Map) return PosOrderRecord.from(direct);
      for (final k in box.keys) {
        final raw = box.get(k);
        if (raw is Map &&
            (raw['stockId']?.toString().trim() == clean ||
                raw['id']?.toString().trim() == clean)) {
          return PosOrderRecord.from(raw);
        }
      }
    } catch (_) {}
    return null;
  }
  static void _appendUnitsGroupedByPurchase(
    List<OrderInvoiceLine> targetLines, {
    required String itemName,
    required int fallbackUnitSale,
    required int fallbackUnitPurchase,
    required List<String> stockIds,
    required int fallbackQty,
  }) {
    if (stockIds.isEmpty) {
      final int uProfit = fallbackUnitPurchase > 0
          ? (fallbackUnitSale - fallbackUnitPurchase)
          : 0;
      targetLines.add(OrderInvoiceLine(
        itemName: itemName,
        hashBadge: '',
        quantity: fallbackQty,
        unitCashPrice: fallbackUnitSale,
        lineCashSubTotal: fallbackUnitSale * fallbackQty,
        unitPurchasePrice: fallbackUnitPurchase,
        unitCashProfit: uProfit,
        lineCashProfit: uProfit * fallbackQty,
      ));
      return;
    }
    final Map<String, List<PosOrderRecord>> buckets = {};
    for (final sid in stockIds) {
      final st = _findStockById(sid);
      final name = (st?['itemName']?.toString().trim().isNotEmpty == true)
          ? st!['itemName'].toString().trim()
          : itemName;
      final int uSale = (st?['salePrice'] as num?)?.toInt() ?? fallbackUnitSale;
      final int uPurch =
          (st?['purchasePrice'] as num?)?.toInt() ?? fallbackUnitPurchase;
      final key = '$name|$uSale|$uPurch';
      buckets.putIfAbsent(key, () => <PosOrderRecord>[]).add({
        'stockId': sid,
        'itemName': name,
        'unitSalePrice': uSale,
        'unitPurchasePrice': uPurch,
      });
    }
    for (final group in buckets.values) {
      final first = group.first;
      final int qty = group.length;
      final int uSale = first['unitSalePrice'] as int;
      final int uPurch = first['unitPurchasePrice'] as int;
      final ids = group.map((e) => e['stockId'].toString()).toList();
      final int uProfit = uPurch > 0 ? (uSale - uPurch) : 0;
      targetLines.add(OrderInvoiceLine(
        itemName: first['itemName'].toString(),
        hashBadge: formatHashBadge(ids),
        quantity: qty,
        unitCashPrice: uSale,
        lineCashSubTotal: uSale * qty,
        unitPurchasePrice: uPurch,
        unitCashProfit: uProfit,
        lineCashProfit: uProfit * qty,
      ));
    }
  }
  static OrderInvoiceSummary buildInvoice(PosOrderRecord order) {
    final int totalContract =
        (order['totalContractAmount'] as num?)?.toInt() ?? 0;
    final List<String> allStockIds = (order['stockIds'] is List)
        ? (order['stockIds'] as List)
            .map((e) => e.toString().trim())
            .where((e) => e.isNotEmpty && e != 'null' && e != 'MULTI_CART')
            .toList()
        : <String>[];
    final singleId = order['stockId']?.toString().trim() ?? '';
    if (allStockIds.isEmpty &&
        singleId.isNotEmpty &&
        singleId != 'null' &&
        singleId != 'MULTI_CART') {
      allStockIds.add(singleId);
    }
    final List<OrderInvoiceLine> lines = [];
    if (order['itemsBreakdown'] is List &&
        (order['itemsBreakdown'] as List).isNotEmpty) {
      for (final rawLine in (order['itemsBreakdown'] as List)) {
        if (rawLine is! Map) continue;
        final orderTopName = (order['itemName']?.toString().trim() ?? '').replaceAll(RegExp(r'\s*\(×\d+\s*پیس\)\s*$'), '');
        final isSingleLine = (order['itemsBreakdown'] as List).length == 1;
        final name = (isSingleLine && orderTopName.isNotEmpty) ? orderTopName : (rawLine['itemName']?.toString().trim() ?? 'آئٹم');
        final int qty =
            ((rawLine['quantity'] as num?)?.toInt() ?? 1).clamp(1, 999);
        final int uSale = (rawLine['unitSalePrice'] as num?)?.toInt() ?? 0;
        final int uPurch = (rawLine['unitPurchasePrice'] as num?)?.toInt() ?? 0;
        final lineIds = (rawLine['stockIds'] is List)
            ? (rawLine['stockIds'] as List)
                .map((e) => e.toString().trim())
                .where((e) => e.isNotEmpty)
                .toList()
            : <String>[];
        _appendUnitsGroupedByPurchase(
          lines,
          itemName: name,
          fallbackUnitSale: uSale,
          fallbackUnitPurchase: uPurch,
          stockIds: lineIds,
          fallbackQty: qty,
        );
      }
    } else if (allStockIds.length > 1) {
      _appendUnitsGroupedByPurchase(
        lines,
        itemName: order['itemName']?.toString().trim() ?? 'آئٹم',
        fallbackUnitSale: 0,
        fallbackUnitPurchase: 0,
        stockIds: allStockIds,
        fallbackQty: allStockIds.length,
      );
    } else {
      final String name =
          (order['itemName']?.toString().trim() ?? 'آئٹم').replaceAll(
        RegExp(r'\s*\(×\d+\s*پیس\)\s*$'),
        '',
      );
      final int qty = ((order['quantity'] as num?)?.toInt() ?? 1).clamp(1, 999);
      final int totalBase = (order['baseValue'] as num?)?.toInt() ?? 0;
      final int fallbackUnitSale = totalBase > 0 ? (totalBase ~/ qty) : 0;
      final int fallbackPurch = (order['purchasePrice'] as num?)?.toInt() ?? 0;
      _appendUnitsGroupedByPurchase(
        lines,
        itemName: name,
        fallbackUnitSale: fallbackUnitSale,
        fallbackUnitPurchase: fallbackPurch,
        stockIds: allStockIds,
        fallbackQty: qty,
      );
    }
    int sumPieces = 0;
    int sumCashBase = 0;
    int sumPurchase = 0;
    int sumCashProfit = 0;
    bool anyPurchase = false;
    final Set<int> distinctUnitSales = {};
    for (final l in lines) {
      sumPieces += l.quantity;
      sumCashBase += l.lineCashSubTotal;
      if (l.unitCashPrice > 0) distinctUnitSales.add(l.unitCashPrice);
      if (l.unitPurchasePrice > 0) {
        anyPurchase = true;
        sumPurchase += (l.unitPurchasePrice * l.quantity);
        sumCashProfit += l.lineCashProfit;
      }
    }
    final int safePieces = sumPieces > 0 ? sumPieces : 1;
    final bool isUniform = distinctUnitSales.length <= 1;
    final int perPieceContract =
        totalContract > 0 ? (totalContract / safePieces).round() : 0;
    final int markupProfit = (totalContract - sumCashBase) > 0
        ? (totalContract - sumCashBase)
        : 0;
    final int grandProfit =
        anyPurchase ? (sumCashProfit + markupProfit) : markupProfit;
    return OrderInvoiceSummary(
      combinedHashBadge: formatHashBadge(allStockIds),
      lines: lines,
      totalPieces: safePieces,
      totalCashBase: sumCashBase,
      totalPurchaseCost: sumPurchase,
      totalCashProfit: sumCashProfit,
      perPieceContractAmount: perPieceContract,
      isUniformPackage: isUniform,
      installmentMarkupProfit: markupProfit,
      totalContractAmount: totalContract,
      grandNetProfit: grandProfit,
      hasPurchaseData: anyPurchase,
    );
  }
}