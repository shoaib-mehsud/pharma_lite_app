import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/mock_pharmacy_data.dart';
import '../models/batch_model.dart';
import '../models/product_model.dart';
import '../services/inventory_service.dart';

enum InventoryFilter { all, lowStock, nearExpiry, expired }

/// Inventory & batch catalog state supporting real-time Firestore + local mode.
class InventoryProvider extends ChangeNotifier {
  InventoryProvider({
    this.useFirebase = false,
    InventoryService? inventoryService,
  }) : _inventoryService = useFirebase
           ? (inventoryService ?? InventoryService())
           : null {
    if (!useFirebase) {
      _products.addAll(MockPharmacyData.initialProducts());
      _batches.addAll(MockPharmacyData.initialBatches());
    }
  }

  final bool useFirebase;
  final InventoryService? _inventoryService;

  final List<ProductModel> _products = [];
  final List<BatchModel> _batches = [];
  final Map<String, List<BatchModel>> _batchesByProduct = {};
  final Map<String, StreamSubscription<List<BatchModel>>> _batchSubs = {};
  StreamSubscription<List<ProductModel>>? _productsSub;

  bool _isBound = false;
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';
  InventoryFilter _filter = InventoryFilter.all;

  List<ProductModel> get allProducts => List.unmodifiable(_products);
  List<BatchModel> get allBatches => List.unmodifiable(_batches);
  String get searchQuery => _searchQuery;
  InventoryFilter get filter => _filter;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Starts or stops Firestore real-time streams based on auth state.
  void bindToAuth(bool isLoggedIn) {
    if (!useFirebase || _inventoryService == null) return;
    if (isLoggedIn && !_isBound) {
      _isBound = true;
      _startStreams();
    } else if (!isLoggedIn && _isBound) {
      _isBound = false;
      _stopStreams();
      _products.clear();
      _batches.clear();
      _batchesByProduct.clear();
      notifyListeners();
    }
  }

  void _startStreams() {
    final service = _inventoryService!;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    _productsSub = service.watchProducts().listen(
      (products) {
        _products
          ..clear()
          ..addAll(products);
        _syncBatchSubscriptions(products);
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (Object e) {
        _isLoading = false;
        _errorMessage = 'Failed to load inventory: $e';
        debugPrint(_errorMessage);
        notifyListeners();
      },
    );
  }

  void _syncBatchSubscriptions(List<ProductModel> products) {
    final service = _inventoryService!;
    final activeIds = products.map((p) => p.id).toSet();

    // Remove subscriptions for deleted products.
    final removedIds = _batchSubs.keys
        .where((id) => !activeIds.contains(id))
        .toList();
    for (final id in removedIds) {
      _batchSubs.remove(id)?.cancel();
      _batchesByProduct.remove(id);
    }

    // Add subscriptions for new products (respects per-product firestore.rules).
    for (final product in products) {
      if (_batchSubs.containsKey(product.id)) continue;
      _batchSubs[product.id] = service
          .watchBatchesForProduct(product.id)
          .listen(
            (batches) {
              _batchesByProduct[product.id] = batches;
              _rebuildFlatBatches();
              notifyListeners();
            },
            onError: (Object e) {
              debugPrint('Batch stream error for ${product.id}: $e');
            },
          );
    }
    _rebuildFlatBatches();
  }

  void _rebuildFlatBatches() {
    _batches
      ..clear()
      ..addAll(_batchesByProduct.values.expand((list) => list));
  }

  void _stopStreams() {
    _productsSub?.cancel();
    _productsSub = null;
    for (final sub in _batchSubs.values) {
      sub.cancel();
    }
    _batchSubs.clear();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setFilter(InventoryFilter filter) {
    _filter = filter;
    notifyListeners();
  }

  List<BatchModel> batchesForProduct(String productId) {
    final list = _batches.where((b) => b.productId == productId).toList();
    list.sort((a, b) => a.expiryDate.compareTo(b.expiryDate));
    return list;
  }

  List<BatchModel> usableBatchesForProduct(String productId, {DateTime? now}) {
    final current = now ?? DateTime.now();
    return batchesForProduct(
      productId,
    ).where((b) => b.isUsableAt(current)).toList();
  }

  bool hasNearExpiryBatch(String productId, {DateTime? now}) {
    final current = now ?? DateTime.now();
    return _batches.any(
      (b) =>
          b.productId == productId &&
          b.remainingQty > 0 &&
          b.isNearExpiryAt(current),
    );
  }

  bool hasExpiredBatch(String productId, {DateTime? now}) {
    final current = now ?? DateTime.now();
    return _batches.any(
      (b) =>
          b.productId == productId &&
          b.remainingQty > 0 &&
          b.isExpiredAt(current),
    );
  }

  List<ProductModel> get filteredProducts {
    final now = DateTime.now();
    final q = _searchQuery.trim().toLowerCase();

    return _products.where((product) {
      if (q.isNotEmpty) {
        final matches =
            product.name.toLowerCase().contains(q) ||
            product.strength.toLowerCase().contains(q) ||
            product.sku.toLowerCase().contains(q) ||
            product.barcode.toLowerCase().contains(q);
        if (!matches) return false;
      }

      switch (_filter) {
        case InventoryFilter.all:
          return true;
        case InventoryFilter.lowStock:
          return product.isLowStock || product.isOutOfStock;
        case InventoryFilter.nearExpiry:
          return hasNearExpiryBatch(product.id, now: now);
        case InventoryFilter.expired:
          return hasExpiredBatch(product.id, now: now);
      }
    }).toList();
  }

  ProductModel? findByBarcode(String barcode) {
    final code = barcode.trim();
    if (code.isEmpty) return null;
    for (final p in _products) {
      if (p.barcode == code) return p;
    }
    return null;
  }

  ProductModel? findById(String productId) {
    for (final p in _products) {
      if (p.id == productId) return p;
    }
    return null;
  }

  /// Auto-generates the next sequential `MED-XXX` SKU.
  String generateNextSku() {
    var maxNum = 0;
    for (final p in _products) {
      final match = RegExp(r'^MED-(\d+)$').firstMatch(p.sku.trim());
      if (match != null) {
        final val = int.tryParse(match.group(1) ?? '') ?? 0;
        if (val > maxNum) maxNum = val;
      }
    }
    return 'MED-${(maxNum + 1).toString().padLeft(3, '0')}';
  }

  Future<void> addProductAsync(ProductModel product) async {
    if (!useFirebase || _inventoryService == null) {
      addProduct(product);
      return;
    }
    await _inventoryService.addProduct(product);
  }

  void addProduct(ProductModel product) {
    _products.add(product);
    notifyListeners();
  }

  Future<void> updateProductAsync(ProductModel updated) async {
    if (!useFirebase || _inventoryService == null) {
      updateProduct(updated);
      return;
    }
    await _inventoryService.updateProduct(updated);
  }

  void updateProduct(ProductModel updated) {
    final idx = _products.indexWhere((p) => p.id == updated.id);
    if (idx == -1) return;
    _products[idx] = updated;
    notifyListeners();
  }

  Future<void> receiveBatchAsync({
    required String productId,
    required String batchNumber,
    required DateTime expiryDate,
    required int quantity,
    required double purchaseCost,
  }) async {
    if (!useFirebase || _inventoryService == null) {
      receiveBatch(
        productId: productId,
        batchNumber: batchNumber,
        expiryDate: expiryDate,
        quantity: quantity,
        purchaseCost: purchaseCost,
      );
      return;
    }
    await _inventoryService.receiveBatch(
      productId: productId,
      batchNumber: batchNumber,
      expiryDate: expiryDate,
      quantity: quantity,
      purchaseCost: purchaseCost,
    );
  }

  void receiveBatch({
    required String productId,
    required String batchNumber,
    required DateTime expiryDate,
    required int quantity,
    required double purchaseCost,
  }) {
    final now = DateTime.now();
    _batches.add(
      BatchModel(
        id: 'batch-${now.millisecondsSinceEpoch}',
        productId: productId,
        batchNumber: batchNumber.trim(),
        expiryDate: expiryDate,
        initialQty: quantity,
        remainingQty: quantity,
        purchaseCost: purchaseCost,
        receivedAt: now,
      ),
    );
    _recomputeProductAggregates(productId, now: now);
    notifyListeners();
  }

  /// Owner-only helper to populate sample medicines & batches into Firestore.
  Future<void> seedDemoDataAsync() async {
    if (!useFirebase || _inventoryService == null) return;
    await _inventoryService.seedDemoData();
  }

  /// Applies FEFO batch quantity deductions after a local POS checkout.
  void applyBatchDeductions(Map<String, int> deductedByBatchId) {
    final now = DateTime.now();
    final affectedProducts = <String>{};

    for (var i = 0; i < _batches.length; i++) {
      final batch = _batches[i];
      final deducted = deductedByBatchId[batch.id];
      if (deducted != null && deducted > 0) {
        _batches[i] = batch.copyWith(
          remainingQty: (batch.remainingQty - deducted).clamp(
            0,
            batch.initialQty,
          ),
        );
        affectedProducts.add(batch.productId);
      }
    }

    for (final productId in affectedProducts) {
      _recomputeProductAggregates(productId, now: now);
    }
    notifyListeners();
  }

  void _recomputeProductAggregates(String productId, {DateTime? now}) {
    final current = now ?? DateTime.now();
    final idx = _products.indexWhere((p) => p.id == productId);
    if (idx == -1) return;

    final usable = _batches.where(
      (b) => b.productId == productId && b.isUsableAt(current),
    );
    final totalStock = usable.fold<int>(0, (sum, b) => sum + b.remainingQty);
    _products[idx] = _products[idx].copyWith(
      totalUsableStock: totalStock,
      activeBatchCount: usable.length,
    );
  }

  @override
  void dispose() {
    _stopStreams();
    super.dispose();
  }
}
