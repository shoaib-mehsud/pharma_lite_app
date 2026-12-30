import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_tokens.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/pharma_card.dart';
import '../../core/widgets/pharma_primary_button.dart';
import '../../core/widgets/pharma_toast.dart';
import '../../models/cart_item_model.dart';
import '../../models/product_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/inventory_provider.dart';
import '../../providers/reports_provider.dart';
import '../../widgets/barcode_scanner_sheet.dart';
import '../../widgets/empty_state_view.dart';
import 'receipt_screen.dart';

/// POS Billing / New Sale screen.
class NewSaleScreen extends StatefulWidget {
  const NewSaleScreen({super.key});

  @override
  State<NewSaleScreen> createState() => _NewSaleScreenState();
}

class _NewSaleScreenState extends State<NewSaleScreen> {
  final _searchController = TextEditingController();
  final _discountController = TextEditingController(text: '0');
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    _discountController.dispose();
    super.dispose();
  }

  void _showToast(String message, {bool isError = false}) {
    if (isError) {
      PharmaToast.showError(context, message);
    } else {
      PharmaToast.showSuccess(context, message);
    }
  }

  void _applyDiscountInput(CartProvider cart, String type, String rawText) {
    final parsed = double.tryParse(rawText.trim());
    if (rawText.trim().isEmpty) {
      cart.setDiscount(type: type, value: 0);
      return;
    }
    if (parsed == null) {
      _showToast('Enter a valid discount number.', isError: true);
      return;
    }
    final err = cart.setDiscount(type: type, value: parsed);
    if (err != null) {
      _showToast(err, isError: true);
    }
  }

  Future<void> _handleScanBarcode() async {
    final code = await BarcodeScannerSheet.show(context);
    if (code == null || !mounted) return;

    final inventory = context.read<InventoryProvider>();
    final cart = context.read<CartProvider>();
    final match = inventory.findByBarcode(code);

    if (match == null) {
      _showToast('No product found for barcode $code.', isError: true);
      return;
    }

    final err = cart.addToCart(match);
    if (err != null) {
      _showToast(err, isError: true);
      return;
    }
    _showToast('Added ${match.displayTitle} to cart.');
  }

  Future<void> _handleConfirmSale() async {
    final auth = context.read<AuthProvider>();
    final cart = context.read<CartProvider>();
    final inventory = context.read<InventoryProvider>();
    final reports = context.read<ReportsProvider>();
    final cashier = auth.currentUser;

    if (cashier == null) {
      _showToast('Please sign in to complete a sale.', isError: true);
      return;
    }
    if (cart.isEmpty) {
      _showToast('Add at least one medicine to the cart.', isError: true);
      return;
    }

    try {
      final sale = await cart.checkoutAsync(
        inventoryProvider: inventory,
        reportsProvider: reports,
        cashier: cashier,
      );
      if (!mounted) return;
      _discountController.text = '0';
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => ReceiptScreen(sale: sale)),
      );
    } catch (e) {
      if (mounted) _showToast(e.toString(), isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final inventory = context.watch<InventoryProvider>();
    final cart = context.watch<CartProvider>();

    final query = _searchQuery.trim().toLowerCase();
    final matchingProducts = inventory.allProducts
        .where((p) {
          if (query.isEmpty) return true;
          return p.name.toLowerCase().contains(query) ||
              p.strength.toLowerCase().contains(query) ||
              p.sku.toLowerCase().contains(query) ||
              p.barcode.toLowerCase().contains(query);
        })
        .take(query.isEmpty ? 3 : 8)
        .toList();

    return Scaffold(
      backgroundColor: AppTokens.scaffoldBg,
      body: SafeArea(
        child: Column(
          children: [
            // Top POS Header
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
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppTokens.primarySoft,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.point_of_sale_rounded,
                      color: AppTokens.primary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'New Sale',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppTokens.textPrimary,
                          ),
                        ),
                        Text(
                          CurrencyFormatter.formatDate(DateTime.now()),
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: AppTokens.textSecondary,
                          ).tabular,
                        ),
                      ],
                    ),
                  ),
                  if (!cart.isEmpty)
                    SizedBox(
                      height: 34,
                      child: TextButton.icon(
                        onPressed: () {
                          cart.clear();
                          _discountController.text = '0';
                        },
                        icon: const Icon(
                          Icons.restart_alt_rounded,
                          size: 16,
                          color: AppTokens.error,
                        ),
                        label: Text(
                          'Clear',
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppTokens.error,
                          ),
                        ),
                        style: TextButton.styleFrom(
                          backgroundColor: AppTokens.errorSoft,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          minimumSize: const Size(0, 34),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Pinned Search / Barcode Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Container(
                height: 46,
                decoration: BoxDecoration(
                  color: AppTokens.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTokens.inputBorder, width: 1),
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
                        onChanged: (val) => setState(() => _searchQuery = val),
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
                    if (_searchQuery.isNotEmpty)
                      IconButton(
                        tooltip: 'Clear search',
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints.tightFor(
                          width: 32,
                          height: 32,
                        ),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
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
            ),

            // Scrollable Billing Body
            Expanded(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Quick-Add Catalog Card
                    PharmaCard(
                      padding: EdgeInsets.zero,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  _searchQuery.trim().isEmpty
                                      ? 'QUICK MATCH'
                                      : 'SEARCH RESULTS (${matchingProducts.length})',
                                  style: GoogleFonts.inter(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.7,
                                    color: AppTokens.primary,
                                  ),
                                ),
                                Text(
                                  'Tap to ring up',
                                  style: GoogleFonts.inter(
                                    fontSize: 11.5,
                                    color: AppTokens.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (matchingProducts.isEmpty)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
                              child: Text(
                                'No medicines match "$_searchQuery".',
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  color: AppTokens.textSecondary,
                                ),
                              ),
                            )
                          else
                            ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: matchingProducts.length,
                              separatorBuilder: (_, _) => const Divider(
                                height: 1,
                                thickness: 1,
                                color: AppTokens.surfaceMuted,
                              ),
                              itemBuilder: (context, index) {
                                final product = matchingProducts[index];
                                return _QuickAddRow(
                                  product: product,
                                  onAdd: () {
                                    HapticFeedback.selectionClick();
                                    final err = cart.addToCart(product);
                                    if (err != null) {
                                      _showToast(err, isError: true);
                                    }
                                  },
                                );
                              },
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Cart Items Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Text(
                              'Cart Items',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                                color: AppTokens.textPrimary,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppTokens.primary,
                                borderRadius: BorderRadius.circular(
                                  AppTokens.radiusPill,
                                ),
                              ),
                              child: Text(
                                '${cart.items.length}',
                                style: GoogleFonts.inter(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppTokens.onPrimary,
                                ).tabular,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            const Icon(
                              Icons.auto_awesome_rounded,
                              size: 14,
                              color: AppTokens.primary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Auto FEFO active',
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppTokens.primary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    if (cart.isEmpty)
                      const PharmaCard(
                        padding: EdgeInsets.all(16),
                        child: EmptyStateView(
                          icon: Icons.shopping_cart_outlined,
                          title: 'Cart is empty',
                          subtitle:
                              'Search or tap + Add on any medicine above to build a bill.',
                        ),
                      )
                    else ...[
                      ...cart.items.map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _CartItemCard(
                            item: item,
                            onIncrement: () {
                              HapticFeedback.selectionClick();
                              final err = cart.incrementQty(item.product.id);
                              if (err != null) _showToast(err, isError: true);
                            },
                            onDecrement: () {
                              HapticFeedback.selectionClick();
                              cart.decrementQty(item.product.id);
                            },
                            onRemove: () => cart.removeItem(item.product.id),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),

                      // Bill Summary & Discount Card
                      PharmaCard(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Bill Summary',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppTokens.textPrimary,
                                  ),
                                ),
                                Text(
                                  '${pluralize(cart.totalUnits, 'unit')} ringing',
                                  style: GoogleFonts.inter(
                                    fontSize: 12.5,
                                    color: AppTokens.textSecondary,
                                  ).tabular,
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            const Divider(
                              height: 1,
                              thickness: 1,
                              color: AppTokens.surfaceMuted,
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Subtotal',
                                  style: GoogleFonts.inter(
                                    fontSize: 13.5,
                                    color: const Color(0xFF475569),
                                  ),
                                ),
                                Text(
                                  CurrencyFormatter.formatPkr(cart.subtotal),
                                  style: GoogleFonts.inter(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppTokens.textPrimary,
                                  ).tabular,
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            // Bill Discount Sub-Container
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppTokens.scaffoldBg,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppTokens.border,
                                  width: 1,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Bill Discount',
                                        style: GoogleFonts.inter(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: AppTokens.textLabel,
                                        ),
                                      ),
                                      Text(
                                        '- ${CurrencyFormatter.formatPkr(cart.discountAmount)}',
                                        style: GoogleFonts.inter(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppTokens.primary,
                                        ).tabular,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),

                                  // Segmented Toggle
                                  Container(
                                    height: 36,
                                    padding: const EdgeInsets.all(3),
                                    decoration: BoxDecoration(
                                      color: AppTokens.surfaceMuted,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: _DiscountSegment(
                                            label: '% Percentage',
                                            selected:
                                                cart.discountType == 'PERCENT',
                                            onTap: () {
                                              _discountController.text = '0';
                                              cart.setDiscount(
                                                type: 'PERCENT',
                                                value: 0,
                                              );
                                            },
                                          ),
                                        ),
                                        Expanded(
                                          child: _DiscountSegment(
                                            label: 'Rs. Fixed',
                                            selected:
                                                cart.discountType == 'FIXED',
                                            onTap: () {
                                              _discountController.text = '0';
                                              cart.setDiscount(
                                                type: 'FIXED',
                                                value: 0,
                                              );
                                            },
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 8),

                                  // Clean single-line Discount Input (no floating cutout)
                                  SizedBox(
                                    height: 44,
                                    child: TextField(
                                      controller: _discountController,
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                            decimal: true,
                                          ),
                                      onChanged: (val) => _applyDiscountInput(
                                        cart,
                                        cart.discountType,
                                        val,
                                      ),
                                      style: GoogleFonts.inter(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: AppTokens.textPrimary,
                                      ).tabular,
                                      cursorColor: AppTokens.primary,
                                      decoration: InputDecoration(
                                        hintText: '0',
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 10,
                                            ),
                                        prefixIcon: Padding(
                                          padding: const EdgeInsets.only(
                                            left: 12,
                                            right: 8,
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                cart.discountType == 'PERCENT'
                                                    ? '%'
                                                    : 'Rs.',
                                                style: GoogleFonts.inter(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w700,
                                                  color: const Color(
                                                    0xFF475569,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Container(
                                                width: 1,
                                                height: 18,
                                                color: AppTokens.border,
                                              ),
                                            ],
                                          ),
                                        ),
                                        prefixIconConstraints:
                                            const BoxConstraints(
                                              minWidth: 0,
                                              minHeight: 0,
                                            ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // Sticky Bottom POS Checkout Dock
            Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(
                  top: BorderSide(color: AppTokens.border, width: 1),
                ),
              ),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Net Payable',
                        style: GoogleFonts.inter(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: AppTokens.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        CurrencyFormatter.formatPkr(cart.netTotal),
                        style: GoogleFonts.inter(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                          color: AppTokens.primary,
                        ).tabular,
                      ),
                    ],
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: PharmaPrimaryButton(
                        label: 'Confirm Sale',
                        leadingIcon: Icons.receipt_long_rounded,
                        trailingIcon: null,
                        isLoading: cart.isCheckingOut,
                        onPressed: cart.isEmpty ? null : _handleConfirmSale,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickAddRow extends StatelessWidget {
  const _QuickAddRow({required this.product, required this.onAdd});

  final ProductModel product;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final isAvailable = product.totalUsableStock > 0;
    final isLow =
        isAvailable && product.totalUsableStock <= product.lowStockThreshold;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.displayTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: isAvailable
                        ? AppTokens.textPrimary
                        : AppTokens.textSecondary,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Text(
                      CurrencyFormatter.formatPkr(product.sellingPrice),
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppTokens.textLabel,
                      ).tabular,
                    ),
                    Text(
                      ' • ',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: AppTokens.textMuted,
                      ),
                    ),
                    if (!isAvailable)
                      Text(
                        'Out of stock / Expired',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppTokens.error,
                        ),
                      )
                    else if (isLow)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1.5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFFBEB),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '${product.totalUsableStock} usable',
                          style: GoogleFonts.inter(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFFB45309),
                          ).tabular,
                        ),
                      )
                    else
                      Text(
                        '${product.totalUsableStock} usable',
                        style: GoogleFonts.inter(
                          fontSize: 12.5,
                          color: AppTokens.textSecondary,
                        ).tabular,
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            height: 34,
            child: OutlinedButton(
              onPressed: isAvailable ? onAdd : null,
              style: OutlinedButton.styleFrom(
                backgroundColor: isAvailable
                    ? AppTokens.primarySoft
                    : AppTokens.surfaceMuted,
                foregroundColor: isAvailable
                    ? AppTokens.primary
                    : AppTokens.textMuted,
                side: BorderSide(
                  color: isAvailable
                      ? const Color(0xFFA7F3D0)
                      : AppTokens.border,
                  width: 1,
                ),
                minimumSize: const Size(0, 34),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                isAvailable ? '+ Add' : 'Unavailable',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CartItemCard extends StatelessWidget {
  const _CartItemCard({
    required this.item,
    required this.onIncrement,
    required this.onDecrement,
    required this.onRemove,
  });

  final CartItemModel item;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return PharmaCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.product.displayTitle,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppTokens.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text:
                                '${CurrencyFormatter.formatPkr(item.product.sellingPrice)} / unit • '
                                '${item.product.totalUsableStock} max',
                            style: GoogleFonts.inter(
                              fontSize: 12.5,
                              color: AppTokens.textSecondary,
                            ).tabular,
                          ),
                          TextSpan(
                            text: ' • FEFO',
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
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 32,
                height: 32,
                child: IconButton(
                  tooltip: 'Remove item',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints.tightFor(
                    width: 32,
                    height: 32,
                  ),
                  style: IconButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: onRemove,
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    size: 18,
                    color: AppTokens.textMuted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                height: 36,
                decoration: BoxDecoration(
                  color: AppTokens.scaffoldBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppTokens.border, width: 1),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _StepperButton(
                      icon: Icons.remove_rounded,
                      onTap: onDecrement,
                    ),
                    SizedBox(
                      width: 34,
                      child: Text(
                        '${item.quantity}',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppTokens.textPrimary,
                        ).tabular,
                      ),
                    ),
                    _StepperButton(icon: Icons.add_rounded, onTap: onIncrement),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Line Total',
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      color: AppTokens.textSecondary,
                    ),
                  ),
                  Text(
                    CurrencyFormatter.formatPkr(item.lineTotal),
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppTokens.textPrimary,
                    ).tabular,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        width: 36,
        height: 36,
        child: Icon(icon, size: 17, color: AppTokens.textPrimary),
      ),
    );
  }
}

class _DiscountSegment extends StatelessWidget {
  const _DiscountSegment({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: AppTokens.textPrimary.withValues(alpha: 0.06),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Center(
          child: Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 12.5,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? AppTokens.primary : AppTokens.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
