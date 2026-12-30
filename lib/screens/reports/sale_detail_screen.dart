import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_tokens.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/pharma_app_bar.dart';
import '../../core/widgets/pharma_card.dart';
import '../../core/widgets/pharma_primary_button.dart';
import '../../models/sale_model.dart';
import '../../providers/auth_provider.dart';
import '../billing/receipt_screen.dart';

/// Dedicated sale invoice detail screen with Owner-only COGS & FEFO profit card.
class SaleDetailScreen extends StatelessWidget {
  const SaleDetailScreen({super.key, required this.sale});

  final SaleModel sale;

  @override
  Widget build(BuildContext context) {
    final isOwner = context.watch<AuthProvider>().isOwner;
    final marginPct = sale.netTotal > 0
        ? (sale.grossProfit / sale.netTotal) * 100
        : 0.0;

    return Scaffold(
      backgroundColor: AppTokens.scaffoldBg,
      appBar: AppBar(
        backgroundColor: AppTokens.scaffoldBg,
        scrolledUnderElevation: 0,
        leading: const PharmaBackButton(),
        title: Text(
          sale.invoiceNumber,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppTokens.textPrimary,
          ).tabular,
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Bill Header & Items Card
              PharmaCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                sale.invoiceNumber,
                                style: GoogleFonts.inter(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppTokens.textPrimary,
                                ).tabular,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                CurrencyFormatter.formatDateTime(
                                  sale.createdAt,
                                ),
                                style: GoogleFonts.inter(
                                  fontSize: 12.5,
                                  color: AppTokens.textSecondary,
                                ).tabular,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppTokens.primarySoft,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            sale.cashierName,
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: AppTokens.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const Divider(
                      height: 1,
                      thickness: 1,
                      color: AppTokens.border,
                    ),
                    const SizedBox(height: 10),
                    ...sale.items.map((item) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.productName,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w600,
                                      color: AppTokens.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    '${item.quantity} × ${CurrencyFormatter.formatPkr(item.unitSellingPrice)}',
                                    style: GoogleFonts.inter(
                                      fontSize: 12.5,
                                      color: AppTokens.textSecondary,
                                    ).tabular,
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              CurrencyFormatter.formatPkr(item.lineTotal),
                              style: GoogleFonts.inter(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                                color: AppTokens.textPrimary,
                              ).tabular,
                            ),
                          ],
                        ),
                      );
                    }),
                    const SizedBox(height: 10),
                    const Divider(
                      height: 1,
                      thickness: 1,
                      color: AppTokens.border,
                    ),
                    const SizedBox(height: 10),
                    _BillRow(
                      label: 'Subtotal',
                      value: CurrencyFormatter.formatPkr(sale.subtotal),
                    ),
                    _BillRow(
                      label: 'Discount',
                      value: sale.discountAmount > 0
                          ? '- ${CurrencyFormatter.formatPkr(sale.discountAmount)}'
                          : 'Rs. 0',
                      valueColor: sale.discountAmount > 0
                          ? AppTokens.primary
                          : AppTokens.textPrimary,
                    ),
                    const SizedBox(height: 6),
                    _BillRow(
                      label: 'Net Total',
                      value: CurrencyFormatter.formatPkr(sale.netTotal),
                      isBold: true,
                      valueColor: AppTokens.primary,
                    ),
                  ],
                ),
              ),

              // RBAC: Owner-Only Financial Breakdown
              if (isOwner) ...[
                const SizedBox(height: 14),
                PharmaCard(
                  padding: const EdgeInsets.all(16),
                  borderColor: AppTokens.primary.withValues(alpha: 0.3),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.lock_outline_rounded,
                            size: 16,
                            color: AppTokens.primary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Owner Financial Breakdown',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppTokens.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ...sale.items.map((item) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTokens.scaffoldBg,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppTokens.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${item.productName} (×${item.quantity})',
                                      style: GoogleFonts.inter(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w600,
                                        color: AppTokens.textPrimary,
                                      ).tabular,
                                    ),
                                  ),
                                  Text(
                                    'COGS: ${CurrencyFormatter.formatPkr(item.lineCogs)}',
                                    style: GoogleFonts.inter(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: AppTokens.textPrimary,
                                    ).tabular,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              ...item.batchesConsumed.map((b) {
                                return Text(
                                  '• ${b.batchNumber}: ${pluralize(b.qtyDeducted, 'unit')} '
                                  '@ ${CurrencyFormatter.formatPkr(b.purchaseCost)}',
                                  style: GoogleFonts.inter(
                                    fontSize: 12,
                                    color: AppTokens.textSecondary,
                                  ).tabular,
                                );
                              }),
                            ],
                          ),
                        );
                      }),
                      const Divider(
                        height: 1,
                        thickness: 1,
                        color: AppTokens.border,
                      ),
                      const SizedBox(height: 10),
                      _BillRow(
                        label: 'Total COGS',
                        value: CurrencyFormatter.formatPkr(sale.totalCogs),
                      ),
                      _BillRow(
                        label:
                            'Gross Profit (${marginPct.toStringAsFixed(1)}%)',
                        value: CurrencyFormatter.formatPkr(sale.grossProfit),
                        isBold: true,
                        valueColor: AppTokens.primary,
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 18),
              PharmaPrimaryButton(
                label: 'View / Share Receipt',
                leadingIcon: Icons.receipt_long_rounded,
                trailingIcon: null,
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ReceiptScreen(sale: sale),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BillRow extends StatelessWidget {
  const _BillRow({
    required this.label,
    required this.value,
    this.isBold = false,
    this.valueColor = AppTokens.textPrimary,
  });

  final String label;
  final String value;
  final bool isBold;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3.5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: isBold ? 14.5 : 13,
              color: isBold ? AppTokens.textPrimary : AppTokens.textSecondary,
              fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: isBold ? 16 : 13.5,
              color: valueColor,
              fontWeight: isBold ? FontWeight.w700 : FontWeight.w600,
            ).tabular,
          ),
        ],
      ),
    );
  }
}
