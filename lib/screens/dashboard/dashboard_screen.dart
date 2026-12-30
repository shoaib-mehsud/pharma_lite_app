import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_tokens.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/pharma_card.dart';
import '../../core/widgets/pharma_primary_button.dart';
import '../../core/widgets/pharma_text_field.dart';
import '../../models/sale_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/inventory_provider.dart';
import '../../providers/reports_provider.dart';
import '../../widgets/empty_state_view.dart';
import '../auth/login_screen.dart';
import '../inventory/add_edit_product_screen.dart';
import '../inventory/receive_stock_screen.dart';
import '../reports/sale_detail_screen.dart';
import 'staff_management_screen.dart';

/// Home dashboard with strict Owner/Staff RBAC.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.onSwitchTab});

  final ValueChanged<int> onSwitchTab;

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning,';
    if (hour < 17) return 'Good afternoon,';
    return 'Good evening,';
  }

  Future<void> _confirmAndLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppTokens.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        ),
        title: Text(
          'Sign Out?',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppTokens.textPrimary,
          ),
        ),
        content: Text(
          'You will be signed out of the current POS session.',
          style: GoogleFonts.inter(
            fontSize: 14,
            color: AppTokens.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppTokens.error,
              minimumSize: const Size(0, 40),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    await context.read<AuthProvider>().logoutAsync();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  void _openProfileSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTokens.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const _ProfileSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final inventory = context.watch<InventoryProvider>();
    final reports = context.watch<ReportsProvider>();

    final user = auth.currentUser;
    final isOwner = auth.isOwner;
    final totalMedicines = inventory.allProducts.length;
    final lowStockCount = reports
        .lowStockProducts(inventory.allProducts)
        .length;
    final nearExpiryCount = reports
        .nearExpiryBatches(inventory.allBatches)
        .length;
    final recentSales = reports.allSales.take(4).toList();

    final todaysRevenue = reports.todaysRevenue;
    final todaysProfit = reports.todaysGrossProfit;
    final todaysBillCount = reports.todaysSales.length;
    final marginPct = todaysRevenue > 0
        ? (todaysProfit / todaysRevenue) * 100
        : 0.0;

    return Scaffold(
      backgroundColor: AppTokens.scaffoldBg,
      body: SafeArea(
        child: Column(
          children: [
            // Top Header Bar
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
                          _greeting(),
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: AppTokens.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                user?.name ?? 'Al-Shifa Pharmacy',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.3,
                                  color: AppTokens.textPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2.5,
                              ),
                              decoration: BoxDecoration(
                                color: isOwner
                                    ? AppTokens.primarySoft
                                    : AppTokens.surfaceMuted,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                user?.role ?? 'STAFF',
                                style: GoogleFonts.inter(
                                  fontSize: 11,
                                  fontWeight: isOwner
                                      ? FontWeight.w700
                                      : FontWeight.w600,
                                  letterSpacing: 0.4,
                                  color: isOwner
                                      ? AppTokens.primary
                                      : const Color(0xFF475569),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (isOwner) ...[
                    _HeaderSquareButton(
                      tooltip: 'Staff Management',
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const StaffManagementScreen(),
                          ),
                        );
                      },
                      child: const Icon(
                        Icons.group_outlined,
                        size: 19,
                        color: AppTokens.primary,
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  _HeaderSquareButton(
                    tooltip: 'Profile',
                    onTap: () => _openProfileSheet(context),
                    child: Text(
                      user?.initials ?? 'PL',
                      style: GoogleFonts.inter(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppTokens.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _HeaderSquareButton(
                    tooltip: 'Logout',
                    onTap: () => _confirmAndLogout(context),
                    child: const Icon(
                      Icons.logout_rounded,
                      size: 18,
                      color: Color(0xFF475569),
                    ),
                  ),
                ],
              ),
            ),

            // Scrollable Dashboard Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Today's Performance Hero Card
                    PharmaCard(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "TODAY'S PERFORMANCE",
                                style: GoogleFonts.inter(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.9,
                                  color: AppTokens.textSecondary,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFECFDF5),
                                  borderRadius: BorderRadius.circular(7),
                                  border: Border.all(
                                    color: const Color(0xFFA7F3D0),
                                    width: 0.8,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 6,
                                      height: 6,
                                      decoration: const BoxDecoration(
                                        color: Color(0xFF047857),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      auth.isFirebaseEnabled
                                          ? 'Live Sync'
                                          : 'Local Demo',
                                      style: GoogleFonts.inter(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF047857),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Today's Net Sales",
                                      style: GoogleFonts.inter(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w500,
                                        color: AppTokens.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      CurrencyFormatter.formatPkr(
                                        todaysRevenue,
                                      ),
                                      style: GoogleFonts.inter(
                                        fontSize: 24,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -0.4,
                                        color: AppTokens.textPrimary,
                                      ).tabular,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${pluralize(todaysBillCount, 'bill')} today',
                                      style: GoogleFonts.inter(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppTokens.primary,
                                      ).tabular,
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                width: 1,
                                height: 54,
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                ),
                                color: AppTokens.border,
                              ),
                              Expanded(
                                child: isOwner
                                    ? Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Flexible(
                                                child: Text(
                                                  'Gross Profit',
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: GoogleFonts.inter(
                                                    fontSize: 12.5,
                                                    fontWeight: FontWeight.w500,
                                                    color:
                                                        AppTokens.textSecondary,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 4),
                                              const Icon(
                                                Icons.lock_outline_rounded,
                                                size: 13,
                                                color: AppTokens.textSecondary,
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            CurrencyFormatter.formatPkr(
                                              todaysProfit,
                                            ),
                                            style: GoogleFonts.inter(
                                              fontSize: 24,
                                              fontWeight: FontWeight.w800,
                                              letterSpacing: -0.4,
                                              color: AppTokens.primary,
                                            ).tabular,
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            '${marginPct.toStringAsFixed(1)}% margin',
                                            style: GoogleFonts.inter(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w500,
                                              color: AppTokens.textSecondary,
                                            ).tabular,
                                          ),
                                        ],
                                      )
                                    : Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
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
                                            '$todaysBillCount',
                                            style: GoogleFonts.inter(
                                              fontSize: 24,
                                              fontWeight: FontWeight.w700,
                                              letterSpacing: -0.3,
                                              color: AppTokens.textPrimary,
                                            ).tabular,
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            'Completed bills',
                                            style: GoogleFonts.inter(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w500,
                                              color: AppTokens.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Balanced 3-Column Stock KPI Strip
                    Row(
                      children: [
                        Expanded(
                          child: _StockKpiTile(
                            icon: Icons.medication_rounded,
                            iconBg: AppTokens.primarySoft,
                            iconColor: AppTokens.primary,
                            value: '$totalMedicines',
                            title: 'Catalog SKUs',
                            hint: 'Active items',
                            onTap: () {
                              inventory.setFilter(InventoryFilter.all);
                              onSwitchTab(1);
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _StockKpiTile(
                            icon: Icons.inventory_2_outlined,
                            iconBg: const Color(0xFFFFFBEB),
                            iconColor: const Color(0xFFB45309),
                            value: '$lowStockCount',
                            title: 'Low Stock',
                            hint: pluralize(lowStockCount, 'item'),
                            onTap: () {
                              inventory.setFilter(InventoryFilter.lowStock);
                              onSwitchTab(1);
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _StockKpiTile(
                            icon: Icons.event_available_outlined,
                            iconBg: const Color(0xFFFFF7ED),
                            iconColor: const Color(0xFFC2410C),
                            value: '$nearExpiryCount',
                            title: 'Near Expiry',
                            hint: 'Within 30d',
                            onTap: () {
                              reports.setSelectedTab(1);
                              onSwitchTab(3);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Quick Actions Strip
                    Row(
                      children: [
                        Expanded(
                          flex: 5,
                          child: SizedBox(
                            height: 46,
                            child: FilledButton(
                              onPressed: () => onSwitchTab(2),
                              style: FilledButton.styleFrom(
                                backgroundColor: AppTokens.primary,
                                foregroundColor: AppTokens.onPrimary,
                                minimumSize: const Size(0, 46),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.point_of_sale_rounded,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      'New Sale',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  const Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 16,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        if (isOwner) ...[
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 3,
                            child: _QuickActionOutlineButton(
                              label: '+ Add Med',
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) =>
                                        const AddEditProductScreen(),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 3,
                            child: _QuickActionOutlineButton(
                              label: 'Receive',
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const ReceiveStockScreen(),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Recent Sales Card
                    PharmaCard(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Recent Sales',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppTokens.textPrimary,
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  reports.setSelectedTab(0);
                                  onSwitchTab(3);
                                },
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  minimumSize: Size.zero,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: Text(
                                  'View All',
                                  style: GoogleFonts.inter(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppTokens.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          if (recentSales.isEmpty)
                            const EmptyStateView(
                              icon: Icons.receipt_long_outlined,
                              title: 'No sales yet',
                              subtitle: 'Completed POS bills will appear here.',
                            )
                          else
                            ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: recentSales.length,
                              separatorBuilder: (_, _) => const Divider(
                                height: 20,
                                color: AppTokens.surfaceMuted,
                              ),
                              itemBuilder: (context, index) {
                                final sale = recentSales[index];
                                return InkWell(
                                  borderRadius: BorderRadius.circular(8),
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) =>
                                            SaleDetailScreen(sale: sale),
                                      ),
                                    );
                                  },
                                  child: _RecentSaleRow(
                                    index: index + 1,
                                    sale: sale,
                                    showProfit: isOwner,
                                  ),
                                );
                              },
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderSquareButton extends StatelessWidget {
  const _HeaderSquareButton({
    required this.tooltip,
    required this.onTap,
    required this.child,
  });

  final String tooltip;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppTokens.surface,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppTokens.border, width: 1),
            ),
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}

class _StockKpiTile extends StatelessWidget {
  const _StockKpiTile({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.value,
    required this.title,
    required this.hint,
    required this.onTap,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String value;
  final String title;
  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PharmaCard(
      padding: const EdgeInsets.all(12),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16, color: iconColor),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.inter(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
              color: AppTokens.textPrimary,
            ).tabular,
          ),
          const SizedBox(height: 2),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppTokens.textLabel,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            hint,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: AppTokens.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionOutlineButton extends StatelessWidget {
  const _QuickActionOutlineButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 46,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          backgroundColor: AppTokens.surface,
          foregroundColor: AppTokens.textPrimary,
          side: const BorderSide(color: AppTokens.inputBorder, width: 1),
          minimumSize: const Size(0, 46),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppTokens.textPrimary,
          ),
        ),
      ),
    );
  }
}

class _RecentSaleRow extends StatelessWidget {
  const _RecentSaleRow({
    required this.index,
    required this.sale,
    required this.showProfit,
  });

  final int index;
  final SaleModel sale;
  final bool showProfit;

  @override
  Widget build(BuildContext context) {
    final timeFormatted = DateFormat('hh:mm a').format(sale.createdAt);

    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: AppTokens.scaffoldBg,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppTokens.border, width: 1),
          ),
          child: Center(
            child: Text(
              index.toString().padLeft(2, '0'),
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF475569),
              ).tabular,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      sale.invoiceNumber,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppTokens.textPrimary,
                      ).tabular,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    timeFormatted,
                    style: GoogleFonts.inter(
                      fontSize: 11.5,
                      color: AppTokens.textMuted,
                    ).tabular,
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                '${pluralize(sale.totalUnits, 'unit')} • ${sale.cashierName}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(
                  fontSize: 12.5,
                  color: AppTokens.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              CurrencyFormatter.formatPkr(sale.netTotal),
              style: GoogleFonts.inter(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: AppTokens.textPrimary,
              ).tabular,
            ),
            if (showProfit)
              Text(
                'Profit: ${CurrencyFormatter.formatPkr(sale.grossProfit)}',
                style: GoogleFonts.inter(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: AppTokens.primary,
                ).tabular,
              ),
          ],
        ),
      ],
    );
  }
}

class _ProfileSheet extends StatefulWidget {
  const _ProfileSheet();

  @override
  State<_ProfileSheet> createState() => _ProfileSheetState();
}

class _ProfileSheetState extends State<_ProfileSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().currentUser;
    _nameController = TextEditingController(text: user?.name ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;
    final error = await context.read<AuthProvider>().updateCurrentUserNameAsync(
      _nameController.text,
    );

    if (!mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: AppTokens.error),
      );
      return;
    }

    Navigator.of(context).pop();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Profile updated.')));
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;
    final isOwner = auth.isOwner;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTokens.inputBorder,
                    borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'My Profile',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppTokens.textPrimary,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: AppTokens.primarySoft,
                    child: Text(
                      user?.initials ?? 'PL',
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        color: AppTokens.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.name ?? 'User',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppTokens.textPrimary,
                          ),
                        ),
                        Text(
                          user?.email ?? '',
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            color: AppTokens.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: isOwner
                                ? AppTokens.primarySoft
                                : AppTokens.surfaceMuted,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            user?.role ?? 'STAFF',
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              color: isOwner
                                  ? AppTokens.primary
                                  : AppTokens.textSecondary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              if (isOwner) ...[
                PharmaTextField(
                  label: 'Display Name',
                  controller: _nameController,
                  hintText: 'Enter your name',
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _handleSave(),
                  prefixIcon: const Icon(
                    Icons.person_outline_rounded,
                    size: 20,
                  ),
                  validator: (value) {
                    if ((value ?? '').trim().isEmpty) {
                      return 'Name cannot be empty.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                PharmaPrimaryButton(
                  label: 'Save Changes',
                  leadingIcon: Icons.check_circle_outline_rounded,
                  trailingIcon: null,
                  isLoading: auth.isLoading,
                  onPressed: _handleSave,
                ),
              ] else
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTokens.scaffoldBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTokens.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        size: 18,
                        color: AppTokens.textSecondary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Contact the Owner to update your profile.',
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            color: AppTokens.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
