/// Frozen record of a single batch deduction during FEFO checkout.
class BatchConsumption {
  const BatchConsumption({
    required this.batchId,
    required this.batchNumber,
    required this.qtyDeducted,
    required this.purchaseCost,
  });

  final String batchId;
  final String batchNumber;
  final int qtyDeducted;
  final double purchaseCost;

  double get totalCost => qtyDeducted * purchaseCost;

  Map<String, dynamic> toMap() {
    return {
      'batchId': batchId,
      'batchNumber': batchNumber,
      'qtyDeducted': qtyDeducted,
      'purchaseCost': purchaseCost,
    };
  }

  factory BatchConsumption.fromMap(Map<String, dynamic> map) {
    return BatchConsumption(
      batchId: (map['batchId'] as String?) ?? '',
      batchNumber: (map['batchNumber'] as String?) ?? '',
      qtyDeducted: ((map['qtyDeducted'] as num?) ?? 0).toInt(),
      purchaseCost: ((map['purchaseCost'] as num?) ?? 0).toDouble(),
    );
  }
}

/// Immutable sale line item with frozen selling price and FEFO batch trail.
class SaleItem {
  const SaleItem({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitSellingPrice,
    required this.lineTotal,
    required this.lineCogs,
    required this.batchesConsumed,
  });

  final String productId;
  final String productName;
  final int quantity;
  final double unitSellingPrice;
  final double lineTotal;
  final double lineCogs;
  final List<BatchConsumption> batchesConsumed;

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'productName': productName,
      'quantity': quantity,
      'unitSellingPrice': unitSellingPrice,
      'lineTotal': lineTotal,
      'lineCogs': lineCogs,
      'batchesConsumed': batchesConsumed.map((b) => b.toMap()).toList(),
    };
  }

  factory SaleItem.fromMap(Map<String, dynamic> map) {
    final rawBatches = (map['batchesConsumed'] as List<dynamic>?) ?? const [];
    return SaleItem(
      productId: (map['productId'] as String?) ?? '',
      productName: (map['productName'] as String?) ?? '',
      quantity: ((map['quantity'] as num?) ?? 0).toInt(),
      unitSellingPrice: ((map['unitSellingPrice'] as num?) ?? 0).toDouble(),
      lineTotal: ((map['lineTotal'] as num?) ?? 0).toDouble(),
      lineCogs: ((map['lineCogs'] as num?) ?? 0).toDouble(),
      batchesConsumed: rawBatches
          .map(
            (e) =>
                BatchConsumption.fromMap(Map<String, dynamic>.from(e as Map)),
          )
          .toList(),
    );
  }
}

/// Completed, immutable POS sale invoice.
class SaleModel {
  const SaleModel({
    required this.id,
    required this.invoiceNumber,
    required this.cashierUid,
    required this.cashierName,
    required this.subtotal,
    required this.discountType,
    required this.discountValue,
    required this.discountAmount,
    required this.netTotal,
    required this.totalCogs,
    required this.grossProfit,
    required this.createdAt,
    required this.items,
  });

  final String id;
  final String invoiceNumber;
  final String cashierUid;
  final String cashierName;
  final double subtotal;

  /// `'PERCENT'` or `'FIXED'`.
  final String discountType;
  final double discountValue;
  final double discountAmount;
  final double netTotal;
  final double totalCogs;
  final double grossProfit;
  final DateTime createdAt;
  final List<SaleItem> items;

  int get totalUnits => items.fold(0, (sum, item) => sum + item.quantity);

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'invoiceNumber': invoiceNumber,
      'cashierUid': cashierUid,
      'cashierName': cashierName,
      'subtotal': subtotal,
      'discountType': discountType,
      'discountValue': discountValue,
      'discountAmount': discountAmount,
      'netTotal': netTotal,
      'totalCogs': totalCogs,
      'grossProfit': grossProfit,
      'createdAt': createdAt.toIso8601String(),
      'items': items.map((i) => i.toMap()).toList(),
    };
  }

  factory SaleModel.fromMap(Map<String, dynamic> map, {String? id}) {
    final rawItems = (map['items'] as List<dynamic>?) ?? const [];
    return SaleModel(
      id: id ?? (map['id'] as String?) ?? '',
      invoiceNumber: (map['invoiceNumber'] as String?) ?? '',
      cashierUid: (map['cashierUid'] as String?) ?? '',
      cashierName: (map['cashierName'] as String?) ?? '',
      subtotal: ((map['subtotal'] as num?) ?? 0).toDouble(),
      discountType: (map['discountType'] as String?) ?? 'FIXED',
      discountValue: ((map['discountValue'] as num?) ?? 0).toDouble(),
      discountAmount: ((map['discountAmount'] as num?) ?? 0).toDouble(),
      netTotal: ((map['netTotal'] as num?) ?? (map['totalAmount'] as num?) ?? 0)
          .toDouble(),
      totalCogs: ((map['totalCogs'] as num?) ?? 0).toDouble(),
      grossProfit: ((map['grossProfit'] as num?) ?? 0).toDouble(),
      createdAt: _parseDate(map['createdAt']),
      items: rawItems
          .map((e) => SaleItem.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList(),
    );
  }

  static DateTime _parseDate(dynamic value) {
    if (value is DateTime) return value;
    if (value is String) return DateTime.parse(value);
    if (value != null) {
      final dynamic dynamicVal = value;
      return dynamicVal.toDate() as DateTime;
    }
    return DateTime.now();
  }
}
