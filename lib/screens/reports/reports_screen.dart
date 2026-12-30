import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_tokens.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/pharma_card.dart';
import '../../core/widgets/pharma_status_badge.dart';
import '../../models/batch_model.dart';
import '../../models/product_model.dart';
import '../../models/sale_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/inventory_provider.dart';
import '../../providers/reports_provider.dart';
import '../../widgets/empty_state_view.dart';
import '../inventory/receive_stock_screen.dart';
import 'sale_detail_screen.dart';

enum _SalesRangeFilter { today, sevenDays, thirtyDays, allTime }

/// Reports & Stock Alerts screen with strict Owner/Staff RBAC.
class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  _SalesRangeFilter _rangeFilter = _SalesRangeFilter.allTime;

  void _openSaleDetail(BuildContext context, SaleModel sale) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => SaleDetailScreen(sale: sale)),
    );
  }

  List<SaleModel> _filterSales(List<SaleModel> allSales) {
    if (_rangeFilter == _SalesRangeFilter.allTime) return allSales;
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final cutoff = switch (_rangeFilter) {
      _SalesRangeFilter.today => todayStart,
      _SalesRangeFilter.sevenDays => todayStart.subtract(
        const Duration(days: 6),
      ),
      _SalesRangeFilter.thirtyDays => todayStart.subtract(
        const Duration(days: 29),
      ),
      _SalesRangeFilter.allTime => DateTime.fromMillisecondsSinceEpoch(0),
    };
    return allSales.where((s) => !s.createdAt.isBefore(cutoff)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final inventory = context.watch<InventoryProvider>();
    final reports = context.watch<ReportsProvider>();

    final isOwner = auth.isOwner;
    final filteredSales = _filterSales(reports.allSales);
    final totalRevenue = filteredSales.fold<double>(
      0.0,
      (sum, s) => sum + s.netTotal,
    );
    final totalCogs = filteredSales.fold<double>(
      0.0,
      (sum, s) => sum + s.totalCogs,
    );
    final totalGrossProfit = totalRevenue - totalCogs;

    final lowStock = reports.lowStockProducts(inventory.allProducts);
    final nearExpiry = reports.nearExpiryBatches(inventory.allBatches);
    final expired = reports.expiredBatches(inventory.allBatches);
    final totalAlerts = lowStock.length + nearExpiry.length + expired.length;

    return Scaffold(
      backgroundColor: AppTokens.scaffoldBg,
      body: SafeArea(
        child: Column(
          children: [
            // Shared Header
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              decoration: const BoxDecoration(
                color: AppTokens.scaffoldBg,
                border: Border(
                  bottom: BorderSide(color: AppTokens.border, width: 1),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'REPORTS & ANALYTICS',
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.0,
                            color: AppTokens.primary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          isOwner
                              ? 'Financial Overview'
                              : 'Sales & Stock Alerts',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.4,
                            color: AppTokens.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Modern Segmented Switcher
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Container(
                height: 44,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppTokens.surfaceMuted,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _TabPill(
                        icon: Icons.receipt_long_rounded,
                        label: 'Sales History',
                        selected: reports.selectedTab == 0,
                        onTap: () => reports.setSelectedTab(0),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: _TabPill(
                        icon: Icons.warning_amber_rounded,
                        label: 'Stock Alerts',
                        badgeCount: totalAlerts,
                        selected: reports.selectedTab == 1,
                        onTap: () => reports.setSelectedTab(1),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Tab Body
            Expanded(
              child: reports.selectedTab == 0
                  ? _SalesHistoryTab(
                      sales: filteredSales,
                      rangeFilter: _rangeFilter,
                      onRangeChanged: (next) {
                        setState(() => _rangeFilter = next);
                      },
                      totalRevenue: totalRevenue,
                      totalCogs: totalCogs,
                      totalGrossProfit: totalGrossProfit,
                      isOwner: isOwner,
                      onTapSale: (sale) => _openSaleDetail(context, sale),
                    )
                  : _StockAlertsTab(
                      lowStock: lowStock,
                      nearExpiry: nearExpiry,
                      expired: expired,
                      isOwner: isOwner,
                      findProduct: inventory.findById,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabPill extends StatelessWidget {
  const _TabPill({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.badgeCount,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int? badgeCount;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
          boxShadow: selected
              ? const [
                  BoxShadow(
                    color: Color(0x0A0F172A),
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 16,
                  color: selected ? AppTokens.primary : AppTokens.textSecondary,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: selected
                          ? AppTokens.textPrimary
                          : AppTokens.textSecondary,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ),
                if (badgeCount != null && badgeCount! > 0) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 1.5,
                    ),
                    decoration: BoxDecoration(
                      color: AppTokens.error,
                      borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                    ),
                    child: Text(
                      '$badgeCount',
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ).tabular,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SalesHistoryTab extends StatelessWidget {
  const _SalesHistoryTab({
    required this.sales,
    required this.rangeFilter,
    required this.onRangeChanged,
    required this.totalRevenue,
    required this.totalCogs,
    required this.totalGrossProfit,
    required this.isOwner,
    required this.onTapSale,
  });

  final List<SaleModel> sales;
  final _SalesRangeFilter rangeFilter;
  final ValueChanged<_SalesRangeFilter> onRangeChanged;
  final double totalRevenue;
  final double totalCogs;
  final double totalGrossProfit;
  final bool isOwner;
  final ValueChanged<SaleModel> onTapSale;

  @override
  Widget build(BuildContext context) {
    final marginPct = totalRevenue > 0
        ? (totalGrossProfit / totalRevenue) * 100
        : 0.0;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Date Range Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _DateChip(
                  label: 'Today',
                  selected: rangeFilter == _SalesRangeFilter.today,
                  onTap: () => onRangeChanged(_SalesRangeFilter.today),
                ),
                const SizedBox(width: 8),
                _DateChip(
                  label: '7 Days',
                  selected: rangeFilter == _SalesRangeFilter.sevenDays,
                  onTap: () => onRangeChanged(_SalesRangeFilter.sevenDays),
                ),
                const SizedBox(width: 8),
                _DateChip(
                  label: '30 Days',
                  selected: rangeFilter == _SalesRangeFilter.thirtyDays,
                  onTap: () => onRangeChanged(_SalesRangeFilter.thirtyDays),
                ),
                const SizedBox(width: 8),
                _DateChip(
                  label: 'All Time',
                  selected: rangeFilter == _SalesRangeFilter.allTime,
                  onTap: () => onRangeChanged(_SalesRangeFilter.allTime),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Executive Summary Card
          PharmaCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'TOTAL NET SALES',
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.7,
                              color: AppTokens.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            CurrencyFormatter.formatPkr(totalRevenue),
                            style: GoogleFonts.inter(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.4,
                              color: AppTokens.textPrimary,
                            ).tabular,
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'TRANSACTIONS',
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.7,
                              color: AppTokens.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            pluralize(sales.length, 'bill'),
                            style: GoogleFonts.inter(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: AppTokens.textPrimary,
                            ).tabular,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                // RBAC: Owner-only Gross Profit & COGS
                if (isOwner) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0FDF4),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFFDCFCE7),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  'GROSS PROFIT',
                                  style: GoogleFonts.inter(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.6,
                                    color: AppTokens.primary,
                                  ),
                                ),
                                const SizedBox(width: 5),
                                const Icon(
                                  Icons.lock_outline_rounded,
                                  size: 12,
                                  color: AppTokens.primary,
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${CurrencyFormatter.formatPkr(totalGrossProfit)} '
                              '(${marginPct.toStringAsFixed(1)}%)',
                              style: GoogleFonts.inter(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppTokens.primary,
                              ).tabular,
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'Total COGS',
                              style: GoogleFonts.inter(
                                fontSize: 11.5,
                                color: AppTokens.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              CurrencyFormatter.formatPkr(totalCogs),
                              style: GoogleFonts.inter(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w600,
                                color: AppTokens.textLabel,
                              ).tabular,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          Text(
            'Completed Bills',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppTokens.textPrimary,
            ),
          ),
          const SizedBox(height: 10),

          if (sales.isEmpty)
            const PharmaCard(
              padding: EdgeInsets.all(16),
              child: EmptyStateView(
                icon: Icons.receipt_long_outlined,
                title: 'No completed sales',
                subtitle: 'No POS bills match the selected timeframe.',
              ),
            )
          else
            ...sales.map((sale) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: PharmaCard(
                  padding: const EdgeInsets.all(14),
                  onTap: () => onTapSale(sale),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              sale.invoiceNumber,
                              style: GoogleFonts.inter(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppTokens.textPrimary,
                              ).tabular,
                            ),
                          ),
                          Text(
                            pluralize(sale.totalUnits, 'unit'),
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppTokens.textSecondary,
                            ).tabular,
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.chevron_right_rounded,
                            size: 18,
                            color: AppTokens.textMuted,
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${CurrencyFormatter.formatDateTime(sale.createdAt)} • ${sale.cashierName}',
                        style: GoogleFonts.inter(
                          fontSize: 12.5,
                          color: AppTokens.textSecondary,
                        ).tabular,
                      ),
                      const SizedBox(height: 10),
                      const Divider(
                        height: 1,
                        thickness: 1,
                        color: AppTokens.surfaceMuted,
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Wrap(
                              spacing: 8,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  'Net: ${CurrencyFormatter.formatPkr(sale.netTotal)}',
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppTokens.textPrimary,
                                  ).tabular,
                                ),
                                if (sale.discountAmount > 0)
                                  Text(
                                    'Disc: -${CurrencyFormatter.formatPkr(sale.discountAmount)}',
                                    style: GoogleFonts.inter(
                                      fontSize: 12,
                                      color: AppTokens.textSecondary,
                                    ).tabular,
                                  ),
                              ],
                            ),
                          ),
                          if (isOwner)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFECFDF5),
                                borderRadius: BorderRadius.circular(7),
                              ),
                              child: Text(
                                'Profit: ${CurrencyFormatter.formatPkr(sale.grossProfit)}',
                                style: GoogleFonts.inter(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF047857),
                                ).tabular,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _DateChip extends StatelessWidget {
  const _DateChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppTokens.primary : AppTokens.surface,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          height: 34,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: selected ? AppTokens.primary : AppTokens.border,
              width: 1,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 12.5,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: selected ? Colors.white : const Color(0xFF475569),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StockAlertsTab extends StatefulWidget {
  const _StockAlertsTab({
    required this.lowStock,
    required this.nearExpiry,
    required this.expired,
    required this.isOwner,
    required this.findProduct,
  });

  final List<ProductModel> lowStock;
  final List<BatchModel> nearExpiry;
  final List<BatchModel> expired;
  final bool isOwner;
  final ProductModel? Function(String productId) findProduct;

  @override
  State<_StockAlertsTab> createState() => _StockAlertsTabState();
}

class _StockAlertsTabState extends State<_StockAlertsTab> {
  final _lowStockKey = GlobalKey();
  final _nearExpiryKey = GlobalKey();
  final _expiredKey = GlobalKey();

  void _scrollTo(GlobalKey key) {
    final targetContext = key.currentContext;
    if (targetContext == null) return;
    Scrollable.ensureVisible(
      targetContext,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 3-Column Summary Strip
          Row(
            children: [
              Expanded(
                child: _AlertCountTile(
                  label: 'Low Stock',
                  count: '${widget.lowStock.length}',
                  unitHint: pluralize(widget.lowStock.length, 'item'),
                  color: const Color(0xFFB45309),
                  onTap: () => _scrollTo(_lowStockKey),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _AlertCountTile(
                  label: 'Near Expiry',
                  count: '${widget.nearExpiry.length}',
                  unitHint: pluralize(
                    widget.nearExpiry.length,
                    'batch',
                    'batches',
                  ),
                  color: const Color(0xFFC2410C),
                  onTap: () => _scrollTo(_nearExpiryKey),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _AlertCountTile(
                  label: 'Expired',
                  count: '${widget.expired.length}',
                  unitHint: pluralize(
                    widget.expired.length,
                    'batch',
                    'batches',
                  ),
                  color: AppTokens.error,
                  onTap: () => _scrollTo(_expiredKey),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // 1. Low Stock Section
          KeyedSubtree(
            key: _lowStockKey,
            child: _AlertSectionHeader(
              title: 'Low Stock Threshold',
              countLabel: pluralize(widget.lowStock.length, 'item'),
              dotColor: const Color(0xFFD97706),
            ),
          ),
          const SizedBox(height: 8),
          if (widget.lowStock.isEmpty)
            const _CompactEmptyAlert(
              title: 'No low stock items',
              subtitle: 'All catalog medicines are above their threshold.',
            )
          else
            ...widget.lowStock.map(
              (product) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: PharmaCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  product.displayTitle,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppTokens.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'SKU ${product.sku} • Threshold: ${product.lowStockThreshold}',
                                  style: GoogleFonts.inter(
                                    fontSize: 12.5,
                                    color: AppTokens.textSecondary,
                                  ).tabular,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          product.totalUsableStock == 0
                              ? const PharmaStatusBadge.expired(
                                  label: 'Out of Stock (0)',
                                )
                              : PharmaStatusBadge.lowStock(
                                  label: '${product.totalUsableStock} left',
                                ),
                        ],
                      ),
                      if (widget.isOwner) ...[
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(6),
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => ReceiveStockScreen(
                                    preselectedProduct: product,
                                  ),
                                ),
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 2,
                              ),
                              child: Text(
                                '+ Receive Stock →',
                                style: GoogleFonts.inter(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppTokens.primary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 16),

          // 2. Near Expiry (<= 30 days)
          KeyedSubtree(
            key: _nearExpiryKey,
            child: _AlertSectionHeader(
              title: 'Near Expiry (≤ 30 Days)',
              countLabel: pluralize(
                widget.nearExpiry.length,
                'batch',
                'batches',
              ),
              dotColor: const Color(0xFFEA580C),
            ),
          ),
          const SizedBox(height: 8),
          if (widget.nearExpiry.isEmpty)
            const _CompactEmptyAlert(
              title: 'No near-expiry batches',
              subtitle: 'No active batches expire within the next 30 days.',
            )
          else
            ...widget.nearExpiry.map((batch) {
              final product = widget.findProduct(batch.productId);
              final daysLeft = batch.expiryDate.difference(now).inDays;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: PharmaCard(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product?.displayTitle ?? batch.productId,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppTokens.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Batch #${batch.batchNumber}',
                              style: GoogleFonts.inter(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                                color: AppTokens.textSecondary,
                              ).tabular,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Expires in ${pluralize(daysLeft, 'day')} • '
                              '${CurrencyFormatter.formatDate(batch.expiryDate)}',
                              style: GoogleFonts.inter(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFFC2410C),
                              ).tabular,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        pluralize(batch.remainingQty, 'unit'),
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppTokens.textPrimary,
                        ).tabular,
                      ),
                    ],
                  ),
                ),
              );
            }),
          const SizedBox(height: 16),

          // 3. Expired Batches
          KeyedSubtree(
            key: _expiredKey,
            child: _AlertSectionHeader(
              title: 'Expired (Excluded from Sale)',
              countLabel: pluralize(widget.expired.length, 'batch', 'batches'),
              dotColor: AppTokens.error,
            ),
          ),
          const SizedBox(height: 8),
          if (widget.expired.isEmpty)
            const _CompactEmptyAlert(
              title: 'All stocks compliant',
              subtitle: 'No expired batches remain in active inventory.',
            )
          else
            ...widget.expired.map((batch) {
              final product = widget.findProduct(batch.productId);
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: PharmaCard(
                  padding: const EdgeInsets.all(14),
                  borderColor: AppTokens.errorBorder,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product?.displayTitle ?? batch.productId,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppTokens.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Batch #${batch.batchNumber}',
                              style: GoogleFonts.inter(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                                color: AppTokens.textSecondary,
                              ).tabular,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Expired ${CurrencyFormatter.formatDate(batch.expiryDate)}',
                              style: GoogleFonts.inter(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                                color: AppTokens.error,
                              ).tabular,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${batch.remainingQty} locked',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppTokens.error,
                        ).tabular,
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _AlertCountTile extends StatelessWidget {
  const _AlertCountTile({
    required this.label,
    required this.count,
    required this.unitHint,
    required this.color,
    required this.onTap,
  });

  final String label;
  final String count;
  final String unitHint;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PharmaCard(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
      onTap: onTap,
      child: Column(
        children: [
          Text(
            label.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.inter(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
              color: AppTokens.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            count,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: color,
            ).tabular,
          ),
          const SizedBox(height: 1),
          Text(
            unitHint,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: AppTokens.textSecondary,
            ).tabular,
          ),
        ],
      ),
    );
  }
}

class _AlertSectionHeader extends StatelessWidget {
  const _AlertSectionHeader({
    required this.title,
    required this.countLabel,
    required this.dotColor,
  });

  final String title;
  final String countLabel;
  final Color dotColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              title,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppTokens.textPrimary,
              ),
            ),
          ],
        ),
        Text(
          countLabel,
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppTokens.textSecondary,
          ).tabular,
        ),
      ],
    );
  }
}

class _CompactEmptyAlert extends StatelessWidget {
  const _CompactEmptyAlert({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return PharmaCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppTokens.primarySoft,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.verified_outlined,
              color: AppTokens.primary,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTokens.textPrimary,
                  ),
                ),
                Text(
                  subtitle,
                  style: GoogleFonts.inter(
                    fontSize: 12.5,
                    color: AppTokens.textSecondary,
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
