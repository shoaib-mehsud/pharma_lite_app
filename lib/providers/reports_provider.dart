import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/batch_model.dart';
import '../models/product_model.dart';
import '../models/sale_model.dart';
import '../services/report_service.dart';

/// Sales history & stock alerts aggregator backed by Firestore or local list.
class ReportsProvider extends ChangeNotifier {
  ReportsProvider({
    List<SaleModel>? initialSales,
    this.useFirebase = false,
    ReportService? reportService,
  }) : _reportService = useFirebase
           ? (reportService ?? ReportService())
           : null {
    if (initialSales != null) {
      _sales.addAll(initialSales);
    }
  }

  final bool useFirebase;
  final ReportService? _reportService;
  final List<SaleModel> _sales = [];
  StreamSubscription<List<SaleModel>>? _salesSub;
  bool _isBound = false;
  int _selectedTab = 0;

  int get selectedTab => _selectedTab;

  void setSelectedTab(int index) {
    if (index < 0 || index > 1 || _selectedTab == index) return;
    _selectedTab = index;
    notifyListeners();
  }

  /// Starts or stops the real-time `sales` stream based on auth state.
  void bindToAuth(bool isLoggedIn) {
    if (!useFirebase || _reportService == null) return;
    if (isLoggedIn && !_isBound) {
      _isBound = true;
      _salesSub = _reportService.watchSales().listen(
        (sales) {
          _sales
            ..clear()
            ..addAll(sales);
          notifyListeners();
        },
        onError: (Object e) {
          debugPrint('Sales stream error: $e');
        },
      );
    } else if (!isLoggedIn && _isBound) {
      _isBound = false;
      _salesSub?.cancel();
      _salesSub = null;
      _sales.clear();
      notifyListeners();
    }
  }

  List<SaleModel> get allSales {
    final copy = List<SaleModel>.from(_sales);
    copy.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return copy;
  }

  List<SaleModel> get todaysSales {
    final now = DateTime.now();
    return allSales.where((s) {
      return s.createdAt.year == now.year &&
          s.createdAt.month == now.month &&
          s.createdAt.day == now.day;
    }).toList();
  }

  double get todaysRevenue => todaysSales.fold(0, (sum, s) => sum + s.netTotal);

  double get todaysCogs => todaysSales.fold(0, (sum, s) => sum + s.totalCogs);

  double get todaysGrossProfit =>
      todaysSales.fold(0, (sum, s) => sum + s.grossProfit);

  double get totalRevenue => _sales.fold(0, (sum, s) => sum + s.netTotal);

  double get totalCogs => _sales.fold(0, (sum, s) => sum + s.totalCogs);

  double get totalGrossProfit =>
      _sales.fold(0, (sum, s) => sum + s.grossProfit);

  void addSale(SaleModel sale) {
    _sales.insert(0, sale);
    notifyListeners();
  }

  List<ProductModel> lowStockProducts(List<ProductModel> products) {
    return products
        .where((p) => p.isLowStock || p.isOutOfStock)
        .toList(growable: false);
  }

  List<BatchModel> nearExpiryBatches(
    List<BatchModel> batches, {
    int withinDays = 30,
  }) {
    final now = DateTime.now();
    final list = batches
        .where(
          (b) => b.remainingQty > 0 && b.isNearExpiryAt(now, days: withinDays),
        )
        .toList();
    list.sort((a, b) => a.expiryDate.compareTo(b.expiryDate));
    return list;
  }

  List<BatchModel> expiredBatches(List<BatchModel> batches) {
    final now = DateTime.now();
    final list = batches
        .where((b) => b.remainingQty > 0 && b.isExpiredAt(now))
        .toList();
    list.sort((a, b) => a.expiryDate.compareTo(b.expiryDate));
    return list;
  }

  @override
  void dispose() {
    _salesSub?.cancel();
    super.dispose();
  }
}
