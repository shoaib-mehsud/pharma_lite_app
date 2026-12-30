import 'package:flutter/foundation.dart';

import '../models/cart_item_model.dart';
import '../models/product_model.dart';
import '../models/sale_model.dart';
import '../models/user_model.dart';
import '../services/fefo_checkout_service.dart';
import 'inventory_provider.dart';
import 'reports_provider.dart';

/// POS billing cart with stock cap validation, bill-level discounts, and FEFO checkout.
class CartProvider extends ChangeNotifier {
  CartProvider({this.useFirebase = false, FefoCheckoutService? checkoutService})
    : _checkoutService = useFirebase
          ? (checkoutService ?? FefoCheckoutService())
          : null;

  final bool useFirebase;
  final FefoCheckoutService? _checkoutService;

  final List<CartItemModel> _items = [];
  String _discountType = 'FIXED'; // 'FIXED' or 'PERCENT'
  double _discountValue = 0;
  bool _isCheckingOut = false;

  List<CartItemModel> get items => List.unmodifiable(_items);
  bool get isEmpty => _items.isEmpty;
  bool get isCheckingOut => _isCheckingOut;
  int get totalUnits => _items.fold(0, (sum, item) => sum + item.quantity);
  String get discountType => _discountType;
  double get discountValue => _discountValue;

  double get subtotal => _items.fold(0, (sum, item) => sum + item.lineTotal);

  double get discountAmount {
    if (subtotal <= 0 || _discountValue <= 0) return 0;
    final raw = _discountType == 'PERCENT'
        ? subtotal * (_discountValue / 100.0)
        : _discountValue;
    return raw.clamp(0.0, subtotal);
  }

  double get netTotal =>
      (subtotal - discountAmount).clamp(0.0, double.infinity);

  String? addToCart(ProductModel product) {
    if (product.totalUsableStock <= 0) {
      return '${product.displayTitle} has no usable stock.';
    }
    final idx = _items.indexWhere((i) => i.product.id == product.id);
    if (idx == -1) {
      _items.add(CartItemModel(product: product, quantity: 1));
    } else {
      final currentQty = _items[idx].quantity;
      if (currentQty >= product.totalUsableStock) {
        return 'Max usable stock (${product.totalUsableStock}) reached.';
      }
      _items[idx] = _items[idx].copyWith(quantity: currentQty + 1);
    }
    notifyListeners();
    return null;
  }

  String? incrementQty(String productId) {
    final idx = _items.indexWhere((i) => i.product.id == productId);
    if (idx == -1) return null;
    final item = _items[idx];
    if (item.quantity >= item.product.totalUsableStock) {
      return 'Only ${item.product.totalUsableStock} usable units available.';
    }
    _items[idx] = item.copyWith(quantity: item.quantity + 1);
    notifyListeners();
    return null;
  }

  void decrementQty(String productId) {
    final idx = _items.indexWhere((i) => i.product.id == productId);
    if (idx == -1) return;
    final item = _items[idx];
    if (item.quantity <= 1) {
      _items.removeAt(idx);
    } else {
      _items[idx] = item.copyWith(quantity: item.quantity - 1);
    }
    notifyListeners();
  }

  void removeItem(String productId) {
    _items.removeWhere((i) => i.product.id == productId);
    if (_items.isEmpty) {
      _discountValue = 0;
    }
    notifyListeners();
  }

  /// Validates and applies a bill-level discount (`PERCENT` or `FIXED`).
  String? setDiscount({required String type, required double value}) {
    if (value < 0) {
      return 'Discount cannot be negative.';
    }
    if (type == 'PERCENT' && value > 100) {
      return 'Percentage discount cannot exceed 100%.';
    }
    if (type == 'FIXED' && value > subtotal) {
      return 'Discount cannot exceed subtotal.';
    }
    _discountType = type;
    _discountValue = value;
    notifyListeners();
    return null;
  }

  void clear() {
    _items.clear();
    _discountType = 'FIXED';
    _discountValue = 0;
    notifyListeners();
  }

  /// Executes atomic Firestore FEFO checkout when enabled, else local FEFO.
  Future<SaleModel> checkoutAsync({
    required InventoryProvider inventoryProvider,
    required ReportsProvider reportsProvider,
    required UserModel cashier,
  }) async {
    if (!useFirebase || _checkoutService == null) {
      return checkout(
        inventoryProvider: inventoryProvider,
        reportsProvider: reportsProvider,
        cashier: cashier,
      );
    }
    if (_items.isEmpty) {
      throw StateError('Cannot checkout an empty cart.');
    }

    _isCheckingOut = true;
    notifyListeners();
    try {
      final sale = await _checkoutService.checkout(
        cartItems: List<CartItemModel>.from(_items),
        discountType: _discountType,
        discountValue: _discountValue,
        cashier: cashier,
      );
      clear();
      return sale;
    } finally {
      _isCheckingOut = false;
      notifyListeners();
    }
  }

  /// Executes local FEFO batch deduction, updates [InventoryProvider], and records [SaleModel].
  SaleModel checkout({
    required InventoryProvider inventoryProvider,
    required ReportsProvider reportsProvider,
    required UserModel cashier,
  }) {
    if (_items.isEmpty) {
      throw StateError('Cannot checkout an empty cart.');
    }

    final now = DateTime.now();
    final deductionsByBatch = <String, int>{};
    final saleItems = <SaleItem>[];
    double totalCogs = 0;

    for (final cartItem in _items) {
      final usableBatches = inventoryProvider.usableBatchesForProduct(
        cartItem.product.id,
        now: now,
      );
      int remainingToFulfill = cartItem.quantity;
      final consumed = <BatchConsumption>[];
      double lineCogs = 0;

      for (final batch in usableBatches) {
        if (remainingToFulfill <= 0) break;
        final take = remainingToFulfill < batch.remainingQty
            ? remainingToFulfill
            : batch.remainingQty;
        if (take <= 0) continue;

        deductionsByBatch[batch.id] = (deductionsByBatch[batch.id] ?? 0) + take;
        consumed.add(
          BatchConsumption(
            batchId: batch.id,
            batchNumber: batch.batchNumber,
            qtyDeducted: take,
            purchaseCost: batch.purchaseCost,
          ),
        );
        lineCogs += take * batch.purchaseCost;
        remainingToFulfill -= take;
      }

      if (remainingToFulfill > 0) {
        throw StateError(
          'Insufficient non-expired stock for ${cartItem.product.displayTitle}.',
        );
      }

      totalCogs += lineCogs;
      saleItems.add(
        SaleItem(
          productId: cartItem.product.id,
          productName: cartItem.product.displayTitle,
          quantity: cartItem.quantity,
          unitSellingPrice: cartItem.product.sellingPrice,
          lineTotal: cartItem.lineTotal,
          lineCogs: lineCogs,
          batchesConsumed: consumed,
        ),
      );
    }

    final saleSubtotal = subtotal;
    final saleDiscount = discountAmount;
    final saleNetTotal = (saleSubtotal - saleDiscount).clamp(
      0.0,
      double.infinity,
    );
    final saleGrossProfit = saleNetTotal - totalCogs;

    final sale = SaleModel(
      id: 'sale-${now.millisecondsSinceEpoch}',
      invoiceNumber:
          'INV-${now.year}-${(now.millisecondsSinceEpoch % 10000).toString().padLeft(4, '0')}',
      cashierUid: cashier.uid,
      cashierName: cashier.name,
      subtotal: saleSubtotal,
      discountType: _discountType,
      discountValue: _discountValue,
      discountAmount: saleDiscount,
      netTotal: saleNetTotal,
      totalCogs: totalCogs,
      grossProfit: saleGrossProfit,
      createdAt: now,
      items: saleItems,
    );

    inventoryProvider.applyBatchDeductions(deductionsByBatch);
    reportsProvider.addSale(sale);
    clear();
    return sale;
  }
}
