import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_tokens.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/pdf_receipt_service.dart';
import '../../core/widgets/pharma_app_bar.dart';
import '../../core/widgets/pharma_card.dart';
import '../../core/widgets/pharma_primary_button.dart';
import '../../core/widgets/pharma_toast.dart';
import '../../models/sale_model.dart';
import '../main_shell_screen.dart';

/// Digital receipt screen with PDF print/preview and WhatsApp share actions.
class ReceiptScreen extends StatefulWidget {
  const ReceiptScreen({super.key, required this.sale});

  final SaleModel sale;

  @override
  State<ReceiptScreen> createState() => _ReceiptScreenState();
}

class _ReceiptScreenState extends State<ReceiptScreen> {
  bool _isSharing = false;
  bool _isPrinting = false;

  Future<void> _handleShare() async {
    setState(() => _isSharing = true);
    try {
      await PdfReceiptService.shareReceipt(widget.sale);
    } catch (e) {
      if (mounted) {
        PharmaToast.showError(context, 'Could not share receipt: $e');
      }
    } finally {
      if (mounted) setState(() => _isSharing = false);
    }
  }

  Future<void> _handlePrint() async {
    setState(() => _isPrinting = true);
    try {
      await PdfReceiptService.printReceipt(widget.sale);
    } catch (e) {
      if (mounted) {
        PharmaToast.showError(context, 'Could not open print preview: $e');
      }
    } finally {
      if (mounted) setState(() => _isPrinting = false);
    }
  }

  void _backToDashboard() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => const MainShellScreen(initialIndex: 0),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final sale = widget.sale;

    return Scaffold(
      backgroundColor: AppTokens.scaffoldBg,
      appBar: AppBar(
        backgroundColor: AppTokens.scaffoldBg,
        scrolledUnderElevation: 0,
        leading: const PharmaBackButton(),
        title: Text(
          'Digital Receipt',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppTokens.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Compact Success Banner
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFA7F3D0), width: 1),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_circle_rounded,
                      color: Color(0xFF059669),
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Sale Completed',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF065F46),
                            ),
                          ),
                          Text(
                            'FEFO stock deducted automatically',
                            style: GoogleFonts.inter(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF047857),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Authentic Thermal Receipt Card
              PharmaCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Column(
                      children: [
                        Text(
                          'Al-Shifa Pharmacy',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.2,
                            color: AppTokens.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'PharmaLite POS • Official Receipt',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: AppTokens.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const _DashedDivider(),
                    const SizedBox(height: 12),

                    _MetaLine(
                      label: 'Bill ID',
                      value: sale.invoiceNumber,
                      tabular: true,
                    ),
                    _MetaLine(
                      label: 'Date & Time',
                      value: CurrencyFormatter.formatDateTime(sale.createdAt),
                      tabular: true,
                    ),
                    _MetaLine(label: 'Cashier', value: sale.cashierName),

                    const SizedBox(height: 12),
                    const _DashedDivider(),
                    const SizedBox(height: 12),

                    // Itemized Rows
                    ...sale.items.map((item) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.productName,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: AppTokens.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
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
                            const SizedBox(width: 8),
                            Text(
                              CurrencyFormatter.formatPkr(item.lineTotal),
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppTokens.textPrimary,
                              ).tabular,
                            ),
                          ],
                        ),
                      );
                    }),

                    const SizedBox(height: 12),
                    const _DashedDivider(),
                    const SizedBox(height: 12),

                    _MetaLine(
                      label: 'Subtotal',
                      value: CurrencyFormatter.formatPkr(sale.subtotal),
                      tabular: true,
                    ),
                    if (sale.discountAmount > 0)
                      _MetaLine(
                        label: sale.discountType == 'PERCENT'
                            ? 'Discount (${sale.discountValue.toStringAsFixed(0)}%)'
                            : 'Discount',
                        value:
                            '- ${CurrencyFormatter.formatPkr(sale.discountAmount)}',
                        valueColor: AppTokens.primary,
                        tabular: true,
                      ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Grand Total',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppTokens.textPrimary,
                          ),
                        ),
                        Text(
                          CurrencyFormatter.formatPkr(sale.netTotal),
                          style: GoogleFonts.inter(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                            color: AppTokens.primary,
                          ).tabular,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Action Stack
              PharmaPrimaryButton(
                label: 'Share PDF (WhatsApp)',
                leadingIcon: Icons.share_rounded,
                trailingIcon: null,
                isLoading: _isSharing,
                onPressed: _handleShare,
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: _isPrinting ? null : _handlePrint,
                  icon: _isPrinting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(
                          Icons.print_outlined,
                          size: 18,
                          color: AppTokens.primary,
                        ),
                  label: Text(
                    'Print / Preview PDF',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14.5,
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
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Balanced Footer Row
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: TextButton.icon(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(
                          Icons.add_shopping_cart_rounded,
                          size: 17,
                        ),
                        label: const Text(
                          'New Sale',
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.ellipsis,
                        ),
                        style: TextButton.styleFrom(
                          backgroundColor: AppTokens.primarySoft,
                          foregroundColor: AppTokens.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: TextButton.icon(
                        onPressed: _backToDashboard,
                        icon: const Icon(Icons.dashboard_outlined, size: 17),
                        label: const Text(
                          'Dashboard',
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.ellipsis,
                        ),
                        style: TextButton.styleFrom(
                          backgroundColor: AppTokens.surfaceMuted,
                          foregroundColor: AppTokens.textLabel,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashedDivider extends StatelessWidget {
  const _DashedDivider();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(double.infinity, 1),
      painter: _DashedLinePainter(color: AppTokens.inputBorder),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  const _DashedLinePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;

    const dashWidth = 5.0;
    const dashSpace = 4.0;
    var x = 0.0;
    while (x < size.width) {
      canvas.drawLine(
        Offset(x, 0),
        Offset((x + dashWidth).clamp(0.0, size.width), 0),
        paint,
      );
      x += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedLinePainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

class _MetaLine extends StatelessWidget {
  const _MetaLine({
    required this.label,
    required this.value,
    this.valueColor = AppTokens.textPrimary,
    this.tabular = false,
  });

  final String label;
  final String value;
  final Color valueColor;
  final bool tabular;

  @override
  Widget build(BuildContext context) {
    final valueStyle = GoogleFonts.inter(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: valueColor,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3.5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 13,
              color: AppTokens.textSecondary,
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: tabular ? valueStyle.tabular : valueStyle,
            ),
          ),
        ],
      ),
    );
  }
}
