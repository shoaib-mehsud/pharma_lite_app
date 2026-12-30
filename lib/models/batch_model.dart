/// Physical stock batch for a medicine, supporting FEFO expiry ordering.
class BatchModel {
  const BatchModel({
    required this.id,
    required this.productId,
    required this.batchNumber,
    required this.expiryDate,
    required this.initialQty,
    required this.remainingQty,
    required this.purchaseCost,
    required this.receivedAt,
  });

  final String id;
  final String productId;
  final String batchNumber;
  final DateTime expiryDate;
  final int initialQty;
  final int remainingQty;
  final double purchaseCost;
  final DateTime receivedAt;

  bool isExpiredAt(DateTime now) => !expiryDate.isAfter(now);

  bool isNearExpiryAt(DateTime now, {int days = 30}) {
    if (isExpiredAt(now)) return false;
    return !expiryDate.isAfter(now.add(Duration(days: days)));
  }

  bool isUsableAt(DateTime now) => remainingQty > 0 && !isExpiredAt(now);

  BatchModel copyWith({
    String? id,
    String? productId,
    String? batchNumber,
    DateTime? expiryDate,
    int? initialQty,
    int? remainingQty,
    double? purchaseCost,
    DateTime? receivedAt,
  }) {
    return BatchModel(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      batchNumber: batchNumber ?? this.batchNumber,
      expiryDate: expiryDate ?? this.expiryDate,
      initialQty: initialQty ?? this.initialQty,
      remainingQty: remainingQty ?? this.remainingQty,
      purchaseCost: purchaseCost ?? this.purchaseCost,
      receivedAt: receivedAt ?? this.receivedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'productId': productId,
      'batchNumber': batchNumber,
      'expiryDate': expiryDate.toIso8601String(),
      'initialQty': initialQty,
      'remainingQty': remainingQty,
      'purchaseCost': purchaseCost,
      'receivedAt': receivedAt.toIso8601String(),
    };
  }

  factory BatchModel.fromMap(Map<String, dynamic> map, {String? id}) {
    return BatchModel(
      id: id ?? (map['id'] as String?) ?? '',
      productId: (map['productId'] as String?) ?? '',
      batchNumber: (map['batchNumber'] as String?) ?? '',
      expiryDate: _parseDate(map['expiryDate']),
      initialQty: ((map['initialQty'] as num?) ?? 0).toInt(),
      remainingQty: ((map['remainingQty'] as num?) ?? 0).toInt(),
      purchaseCost: ((map['purchaseCost'] as num?) ?? 0).toDouble(),
      receivedAt: _parseDate(map['receivedAt']),
    );
  }

  static DateTime _parseDate(dynamic value) {
    if (value is DateTime) return value;
    if (value is String) return DateTime.parse(value);
    if (value != null) {
      // Supports Firestore Timestamp.toDate() without importing cloud_firestore.
      final dynamic dynamicVal = value;
      return dynamicVal.toDate() as DateTime;
    }
    return DateTime.now();
  }
}
