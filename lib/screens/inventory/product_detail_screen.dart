import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_tokens.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/pharma_app_bar.dart';
import '../../core/widgets/pharma_card.dart';
import '../../core/widgets/pharma_med_avatar.dart';
import '../../core/widgets/pharma_primary_button.dart';
import '../../core/widgets/pharma_status_badge.dart';
import '../../models/batch_model.dart';
import '../../models/product_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/inventory_provider.dart';
import '../../widgets/empty_state_view.dart';
import 'add_edit_product_screen.dart';
import 'receive_stock_screen.dart';

/// Dedicated medicine detail and FEFO-ordered batch list screen.
class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({super.key, required this.productId});

  final String productId;

  PharmaStatusBadge _overallBadge(
    ProductModel product,
    bool hasNearExpiry,
    bool hasExpired,
  ) {
    if (product.isOutOfStock) {
      return const PharmaStatusBadge.expired(label: 'Out of Stock');
    }
    if (hasExpired) return const PharmaStatusBadge.expired();
    if (product.isLowStock) return const PharmaStatusBadge.lowStock();
    if (hasNearExpiry) return const PharmaStatusBadge.nearExpiry();
    return const PharmaStatusBadge.inStock();
  }

  Future<void> _copyBarcode(BuildContext context, String barcode) async {
    await Clipboard.setData(ClipboardData(text: barcode));
    HapticFeedback.lightImpact();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          content: const Text('Barcode copied'),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final inventory = context.watch<InventoryProvider>();

    final product = inventory.findById(productId);
    if (product == null) {
      return Scaffold(
        backgroundColor: AppTokens.scaffoldBg,
        appBar: AppBar(
          leading: const PharmaBackButton(),
          title: const Text('Medicine Details'),
        ),
        body: const EmptyStateView(
          icon: Icons.medication_outlined,
          title: 'Medicine not found',
          subtitle: 'This catalog record is no longer available.',
        ),
      );
    }

    final isOwner = auth.isOwner;
    final now = DateTime.now();
    final batches = inventory.batchesForProduct(product.id);
    final hasNearExpiry = inventory.hasNearExpiryBatch(product.id, now: now);
    final hasExpired = inventory.hasExpiredBatch(product.id, now: now);
    final firstUsableIndex = batches.indexWhere((b) => b.isUsableAt(now));

    return Scaffold(
      backgroundColor: AppTokens.scaffoldBg,
      appBar: AppBar(
        backgroundColor: AppTokens.scaffoldBg,
        scrolledUnderElevation: 0,
        leading: const PharmaBackButton(),
        title: Text(
          'Medicine Details',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppTokens.textPrimary,
          ),
        ),
        actions: [
          if (isOwner)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: SizedBox(
                  height: 34,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              AddEditProductScreen(existingProduct: product),
                        ),
                      );
                    },
                    icon: const Icon(
                      Icons.edit_outlined,
                      size: 14,
                      color: AppTokens.primary,
                    ),
                    label: Text(
                      'Edit',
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
                      minimumSize: const Size(0, 34),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Hero Summary & Hairline 2x2 Metrics Card
              PharmaCard(
                padding: EdgeInsets.zero,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppTokens.radiusCard),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            PharmaMedAvatar(
                              dosageForm: product.dosageForm,
                              isExpired: hasExpired || product.isOutOfStock,
                              size: 46,
                              borderRadius: 12,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    product.displayTitle,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: -0.3,
                                      color: AppTokens.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${product.dosageForm} • SKU ${product.sku}',
                                    style: GoogleFonts.inter(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: AppTokens.textSecondary,
                                    ).tabular,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            _overallBadge(product, hasNearExpiry, hasExpired),
                          ],
                        ),
                      ),
                      const Divider(
                        height: 1,
                        thickness: 1,
                        color: AppTokens.border,
                      ),
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: _HairlineMetricCell(
                                label: 'Selling Price',
                                value: CurrencyFormatter.formatPkr(
                                  product.sellingPrice,
                                ),
                                valueColor: AppTokens.primary,
                                valueSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const VerticalDivider(
                              width: 1,
                              thickness: 1,
                              color: AppTokens.border,
                            ),
                            Expanded(
                              child: _HairlineMetricCell(
                                label: 'Usable Stock',
                                value: pluralize(
                                  product.totalUsableStock,
                                  'unit',
                                ),
                                valueColor: AppTokens.textPrimary,
                                valueSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Divider(
                        height: 1,
                        thickness: 1,
                        color: AppTokens.border,
                      ),
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: _HairlineMetricCell(
                                label: 'Low-Stock Alert',
                                value:
                                    '≤ ${pluralize(product.lowStockThreshold, 'unit')}',
                                valueColor: AppTokens.textPrimary,
                                valueSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const VerticalDivider(
                              width: 1,
                              thickness: 1,
                              color: AppTokens.border,
                            ),
                            Expanded(
                              child: _BarcodeMetricCell(
                                barcode: product.barcode,
                                onCopy: product.barcode.isEmpty
                                    ? null
                                    : () => _copyBarcode(
                                        context,
                                        product.barcode,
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
              const SizedBox(height: 20),

              // Stock Batches Header
              Row(
                children: [
                  Text(
                    'Stock Batches (${batches.length})',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppTokens.textPrimary,
                    ).tabular,
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppTokens.primarySoft,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'FEFO Order',
                      style: GoogleFonts.inter(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppTokens.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              if (batches.isEmpty)
                const PharmaCard(
                  padding: EdgeInsets.all(16),
                  child: EmptyStateView(
                    icon: Icons.layers_clear_outlined,
                    title: 'No stock batches yet',
                    subtitle:
                        'Receive a batch to track expiry dates and usable inventory.',
                  ),
                )
              else
                ...batches.asMap().entries.map((entry) {
                  final idx = entry.key;
                  final batch = entry.value;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _BatchCard(
                      batch: batch,
                      now: now,
                      isNextToSell: idx == firstUsableIndex,
                      showPurchaseCost: isOwner,
                    ),
                  );
                }),
            ],
          ),
        ),
      ),
      bottomNavigationBar: isOwner
          ? Container(
              decoration: const BoxDecoration(
                color: AppTokens.surface,
                border: Border(
                  top: BorderSide(color: AppTokens.border, width: 1),
                ),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  child: PharmaPrimaryButton(
                    label: 'Receive Stock Batch',
                    leadingIcon: Icons.move_to_inbox_rounded,
                    trailingIcon: null,
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              ReceiveStockScreen(preselectedProduct: product),
                        ),
                      );
                    },
                  ),
                ),
              ),
            )
          : null,
    );
  }
}

class _HairlineMetricCell extends StatelessWidget {
  const _HairlineMetricCell({
    required this.label,
    required this.value,
    required this.valueColor,
    required this.valueSize,
    required this.fontWeight,
  });

  final String label;
  final String value;
  final Color valueColor;
  final double valueSize;
  final FontWeight fontWeight;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppTokens.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.inter(
              fontSize: valueSize,
              fontWeight: fontWeight,
              color: valueColor,
            ).tabular,
          ),
        ],
      ),
    );
  }
}

class _BarcodeMetricCell extends StatelessWidget {
  const _BarcodeMetricCell({required this.barcode, this.onCopy});

  final String barcode;
  final VoidCallback? onCopy;

  @override
  Widget build(BuildContext context) {
    final hasBarcode = barcode.isNotEmpty;

    return InkWell(
      onTap: onCopy,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Barcode',
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppTokens.textSecondary,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: Text(
                    hasBarcode ? barcode : 'Not assigned',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: hasBarcode
                          ? AppTokens.textPrimary
                          : AppTokens.textMuted,
                    ).tabular,
                  ),
                ),
                if (hasBarcode) ...[
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.copy_rounded,
                    size: 14,
                    color: AppTokens.textSecondary,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BatchCard extends StatelessWidget {
  const _BatchCard({
    required this.batch,
    required this.now,
    required this.isNextToSell,
    required this.showPurchaseCost,
  });

  final BatchModel batch;
  final DateTime now;
  final bool isNextToSell;
  final bool showPurchaseCost;

  PharmaStatusBadge _statusBadge(bool isExpired, bool isNearExpiry) {
    if (isExpired) return const PharmaStatusBadge.expired();
    if (isNearExpiry) return const PharmaStatusBadge.nearExpiry();
    return const PharmaStatusBadge.active();
  }

  @override
  Widget build(BuildContext context) {
    final isExpired = batch.isExpiredAt(now);
    final isNearExpiry = batch.isNearExpiryAt(now);

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'Batch #${batch.batchNumber}',
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppTokens.textPrimary,
                    ).tabular,
                  ),
                  if (isNextToSell)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppTokens.primary,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'Next to Sell (FEFO)',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${batch.remainingQty} / ${batch.initialQty}',
              style: GoogleFonts.inter(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: isExpired ? AppTokens.error : AppTokens.textPrimary,
              ).tabular,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Expires: ${CurrencyFormatter.formatDate(batch.expiryDate)}',
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: isExpired ? AppTokens.error : const Color(0xFF475569),
              ).tabular,
            ),
            _statusBadge(isExpired, isNearExpiry),
          ],
        ),
        if (showPurchaseCost) ...[
          const SizedBox(height: 10),
          Divider(
            height: 1,
            thickness: 1,
            color: isNextToSell
                ? const Color(0xFFDCFCE7)
                : AppTokens.surfaceMuted,
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  'Purchase Cost / Unit: ${CurrencyFormatter.formatPkr(batch.purchaseCost)}',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTokens.textPrimary,
                  ).tabular,
                ),
              ),
              const SizedBox(width: 8),
              const PharmaStatusBadge.ownerOnly(),
            ],
          ),
        ],
      ],
    );

    if (isNextToSell) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFF0FDF4),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTokens.primary, width: 1.2),
        ),
        child: content,
      );
    }

    return PharmaCard(
      padding: const EdgeInsets.all(16),
      borderColor: isExpired ? AppTokens.errorBorder : AppTokens.border,
      child: content,
    );
  }
}
