import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/theme/app_tokens.dart';
import '../core/utils/currency_formatter.dart';
import '../core/utils/formatters.dart';
import '../core/widgets/pharma_card.dart';
import '../core/widgets/pharma_med_avatar.dart';
import '../core/widgets/pharma_status_badge.dart';
import '../models/product_model.dart';

/// Non-truncating medicine catalog card displaying dosage-form avatar,
/// name, price, SKU, semantic status badge, and full stock/batch summary.
class MedicineCard extends StatelessWidget {
  const MedicineCard({
    super.key,
    required this.product,
    this.hasNearExpiry = false,
    this.hasExpired = false,
    this.onTap,
  });

  final ProductModel product;
  final bool hasNearExpiry;
  final bool hasExpired;
  final VoidCallback? onTap;

  PharmaStatusBadge _buildStatusBadge() {
    if (product.isOutOfStock) {
      return const PharmaStatusBadge.expired(label: 'Out of Stock');
    }
    if (hasExpired) {
      return const PharmaStatusBadge.expired();
    }
    if (product.isLowStock) {
      return const PharmaStatusBadge.lowStock();
    }
    if (hasNearExpiry) {
      return const PharmaStatusBadge.nearExpiry();
    }
    return const PharmaStatusBadge.inStock();
  }

  @override
  Widget build(BuildContext context) {
    final stockSummary =
        '${pluralize(product.totalUsableStock, 'unit')} • '
        '${pluralize(product.activeBatchCount, 'batch', 'batches')}';

    return PharmaCard(
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PharmaMedAvatar(
            dosageForm: product.dosageForm,
            isExpired: hasExpired || product.isOutOfStock,
            size: 42,
            borderRadius: 10,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Line 1: Medicine Name + Selling Price
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        product.displayTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: AppTokens.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      CurrencyFormatter.formatPkr(product.sellingPrice),
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppTokens.primary,
                      ).tabular,
                    ),
                  ],
                ),
                const SizedBox(height: 3),

                // Line 2: Dosage Form • SKU
                Text(
                  '${product.dosageForm} • ${product.sku}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: AppTokens.textSecondary,
                  ).tabular,
                ),
                const SizedBox(height: 10),

                // Line 3: Status Badge + Full Stock & Batch Count + Chevron
                Row(
                  children: [
                    _buildStatusBadge(),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        stockSummary,
                        textAlign: TextAlign.right,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppTokens.textLabel,
                        ).tabular,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: AppTokens.textMuted,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
