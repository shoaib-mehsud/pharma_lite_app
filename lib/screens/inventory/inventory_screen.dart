import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_tokens.dart';
import '../../core/utils/formatters.dart';
import '../../providers/auth_provider.dart';
import '../../providers/inventory_provider.dart';
import '../../widgets/barcode_scanner_sheet.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/medicine_card.dart';
import 'add_edit_product_screen.dart';
import 'product_detail_screen.dart';
import 'receive_stock_screen.dart';

/// Medicine catalog & batch inventory screen.
class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _handleScanBarcode() async {
    final code = await BarcodeScannerSheet.show(context);
    if (code == null || !mounted) return;

    final inventory = context.read<InventoryProvider>();
    final match = inventory.findByBarcode(code);
    if (match == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No product found for barcode $code.'),
          backgroundColor: AppTokens.error,
        ),
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProductDetailScreen(productId: match.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final inventory = context.watch<InventoryProvider>();
    final isOwner = auth.isOwner;
    final now = DateTime.now();

    final allProducts = inventory.allProducts;
    final filtered = inventory.filteredProducts;

    final lowCount = allProducts
        .where((p) => p.isLowStock || p.isOutOfStock)
        .length;
    final nearExpiryCount = allProducts
        .where((p) => inventory.hasNearExpiryBatch(p.id, now: now))
        .length;
    final expiredCount = allProducts
        .where((p) => inventory.hasExpiredBatch(p.id, now: now))
        .length;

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
                    child: Text(
                      'Inventory',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.4,
                        color: AppTokens.textPrimary,
                      ),
                    ),
                  ),
                  if (isOwner) ...[
                    SizedBox(
                      height: 38,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const ReceiveStockScreen(),
                            ),
                          );
                        },
                        icon: const Icon(
                          Icons.move_to_inbox_outlined,
                          size: 16,
                          color: AppTokens.primary,
                        ),
                        label: Text(
                          'Receive',
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppTokens.primary,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: AppTokens.surface,
                          foregroundColor: AppTokens.primary,
                          side: const BorderSide(
                            color: AppTokens.inputBorder,
                            width: 1,
                          ),
                          minimumSize: const Size(0, 38),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      height: 38,
                      child: FilledButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const AddEditProductScreen(),
                            ),
                          );
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: AppTokens.primary,
                          foregroundColor: AppTokens.onPrimary,
                          minimumSize: const Size(0, 38),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          '+ Add Med',
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppTokens.onPrimary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Search + Barcode Input + Filter Chips
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
              child: Column(
                children: [
                  Container(
                    height: 46,
                    decoration: BoxDecoration(
                      color: AppTokens.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppTokens.inputBorder,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        const SizedBox(width: 12),
                        const Icon(
                          Icons.search_rounded,
                          size: 20,
                          color: AppTokens.textSecondary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            onChanged: inventory.setSearchQuery,
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              color: AppTokens.textPrimary,
                            ),
                            cursorColor: AppTokens.primary,
                            decoration: InputDecoration(
                              hintText: 'Search medicine, SKU, or barcode...',
                              hintStyle: GoogleFonts.inter(
                                fontSize: 13.5,
                                color: AppTokens.textMuted,
                              ),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              filled: false,
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 10,
                              ),
                            ),
                          ),
                        ),
                        if (inventory.searchQuery.isNotEmpty)
                          IconButton(
                            tooltip: 'Clear search',
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints.tightFor(
                              width: 32,
                              height: 32,
                            ),
                            onPressed: () {
                              _searchController.clear();
                              inventory.setSearchQuery('');
                            },
                            icon: const Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: AppTokens.textSecondary,
                            ),
                          ),
                        Container(
                          width: 1,
                          height: 22,
                          margin: const EdgeInsets.symmetric(horizontal: 6),
                          color: AppTokens.border,
                        ),
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: Material(
                            color: AppTokens.primarySoft,
                            borderRadius: BorderRadius.circular(8),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(8),
                              onTap: _handleScanBarcode,
                              child: const SizedBox(
                                width: 34,
                                height: 34,
                                child: Icon(
                                  Icons.qr_code_scanner_rounded,
                                  size: 18,
                                  color: AppTokens.primary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _FilterChip(
                          label: 'All (${allProducts.length})',
                          selected: inventory.filter == InventoryFilter.all,
                          onTap: () => inventory.setFilter(InventoryFilter.all),
                        ),
                        const SizedBox(width: 8),
                        _FilterChip(
                          label: 'Low Stock ($lowCount)',
                          selected:
                              inventory.filter == InventoryFilter.lowStock,
                          onTap: () =>
                              inventory.setFilter(InventoryFilter.lowStock),
                        ),
                        const SizedBox(width: 8),
                        _FilterChip(
                          label: 'Near Expiry ($nearExpiryCount)',
                          selected:
                              inventory.filter == InventoryFilter.nearExpiry,
                          onTap: () =>
                              inventory.setFilter(InventoryFilter.nearExpiry),
                        ),
                        const SizedBox(width: 8),
                        _FilterChip(
                          label: 'Expired ($expiredCount)',
                          selected: inventory.filter == InventoryFilter.expired,
                          onTap: () =>
                              inventory.setFilter(InventoryFilter.expired),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Medicine List
            Expanded(
              child: inventory.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : filtered.isEmpty
                  ? (inventory.useFirebase &&
                            isOwner &&
                            allProducts.isEmpty &&
                            inventory.searchQuery.isEmpty &&
                            inventory.filter == InventoryFilter.all)
                        ? EmptyStateView(
                            icon: Icons.cloud_upload_outlined,
                            title: 'Your Firestore catalog is empty',
                            subtitle:
                                'Add your first medicine or seed the sample Pakistani pharmacy dataset for quick testing.',
                            actionLabel: 'Seed Demo Data',
                            onAction: () async {
                              try {
                                await inventory.seedDemoDataAsync();
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Sample medicines & batches seeded to Firestore.',
                                      ),
                                    ),
                                  );
                                }
                              } catch (e) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Seed failed: $e'),
                                      backgroundColor: AppTokens.error,
                                    ),
                                  );
                                }
                              }
                            },
                          )
                        : EmptyStateView(
                            icon: Icons.medication_outlined,
                            title: 'No medicines found',
                            subtitle:
                                'Try clearing your search or selecting a different stock filter.',
                            actionLabel: 'Reset Filters',
                            onAction: () {
                              _searchController.clear();
                              inventory.setSearchQuery('');
                              inventory.setFilter(InventoryFilter.all);
                            },
                          )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final product = filtered[index];
                        return MedicineCard(
                          product: product,
                          hasNearExpiry: inventory.hasNearExpiryBatch(
                            product.id,
                            now: now,
                          ),
                          hasExpired: inventory.hasExpiredBatch(
                            product.id,
                            now: now,
                          ),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    ProductDetailScreen(productId: product.id),
                              ),
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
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
          height: 36,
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
                color: selected ? AppTokens.onPrimary : const Color(0xFF475569),
              ).tabular,
            ),
          ),
        ),
      ),
    );
  }
}
