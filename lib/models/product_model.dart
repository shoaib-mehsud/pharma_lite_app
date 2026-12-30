/// Medicine catalog entity separated from physical stock batches.
class ProductModel {
  const ProductModel({
    required this.id,
    required this.sku,
    required this.name,
    required this.strength,
    required this.dosageForm,
    this.barcode = '',
    required this.sellingPrice,
    required this.lowStockThreshold,
    required this.totalUsableStock,
    required this.activeBatchCount,
  });

  final String id;
  final String sku;
  final String name;
  final String strength;
  final String dosageForm;
  final String barcode;
  final double sellingPrice;
  final int lowStockThreshold;
  final int totalUsableStock;
  final int activeBatchCount;

  String get displayTitle => '$name $strength'.trim();
  bool get isOutOfStock => totalUsableStock <= 0;
  bool get isLowStock =>
      totalUsableStock > 0 && totalUsableStock <= lowStockThreshold;

  ProductModel copyWith({
    String? id,
    String? sku,
    String? name,
    String? strength,
    String? dosageForm,
    String? barcode,
    double? sellingPrice,
    int? lowStockThreshold,
    int? totalUsableStock,
    int? activeBatchCount,
  }) {
    return ProductModel(
      id: id ?? this.id,
      sku: sku ?? this.sku,
      name: name ?? this.name,
      strength: strength ?? this.strength,
      dosageForm: dosageForm ?? this.dosageForm,
      barcode: barcode ?? this.barcode,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
      totalUsableStock: totalUsableStock ?? this.totalUsableStock,
      activeBatchCount: activeBatchCount ?? this.activeBatchCount,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'sku': sku,
      'name': name,
      'strength': strength,
      'dosageForm': dosageForm,
      'barcode': barcode,
      'sellingPrice': sellingPrice,
      'lowStockThreshold': lowStockThreshold,
      'totalUsableStock': totalUsableStock,
      'activeBatchCount': activeBatchCount,
    };
  }

  factory ProductModel.fromMap(Map<String, dynamic> map, {String? id}) {
    return ProductModel(
      id: id ?? (map['id'] as String?) ?? '',
      sku: (map['sku'] as String?) ?? '',
      name: (map['name'] as String?) ?? '',
      strength: (map['strength'] as String?) ?? '',
      dosageForm: (map['dosageForm'] as String?) ?? 'Tablet',
      barcode: (map['barcode'] as String?) ?? '',
      sellingPrice: ((map['sellingPrice'] as num?) ?? 0).toDouble(),
      lowStockThreshold: ((map['lowStockThreshold'] as num?) ?? 10).toInt(),
      totalUsableStock: ((map['totalUsableStock'] as num?) ?? 0).toInt(),
      activeBatchCount: ((map['activeBatchCount'] as num?) ?? 0).toInt(),
    );
  }
}
