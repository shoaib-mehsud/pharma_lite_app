import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_tokens.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/pharma_app_bar.dart';
import '../../core/widgets/pharma_card.dart';
import '../../core/widgets/pharma_med_avatar.dart';
import '../../core/widgets/pharma_primary_button.dart';
import '../../core/widgets/pharma_text_field.dart';
import '../../core/widgets/pharma_toast.dart';
import '../../models/product_model.dart';
import '../../providers/inventory_provider.dart';
import '../../widgets/barcode_scanner_sheet.dart';

/// Owner-only form to receive a new stock batch with future expiry & cost price.
class ReceiveStockScreen extends StatefulWidget {
  const ReceiveStockScreen({super.key, this.preselectedProduct});

  final ProductModel? preselectedProduct;

  @override
  State<ReceiveStockScreen> createState() => _ReceiveStockScreenState();
}

class _ReceiveStockScreenState extends State<ReceiveStockScreen> {
  final _formKey = GlobalKey<FormState>();
  final _batchController = TextEditingController();
  final _qtyController = TextEditingController();
  final _costController = TextEditingController();

  String? _selectedProductId;
  String? _medicineError;
  DateTime? _expiryDate;
  String? _expiryError;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _selectedProductId = widget.preselectedProduct?.id;
  }

  @override
  void dispose() {
    _batchController.dispose();
    _qtyController.dispose();
    _costController.dispose();
    super.dispose();
  }

  bool _isStrictlyFutureDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final chosen = DateTime(date.year, date.month, date.day);
    return chosen.isAfter(today);
  }

  Future<void> _scanMedicineBarcode() async {
    final code = await BarcodeScannerSheet.show(context);
    if (code == null || !mounted) return;

    final inventory = context.read<InventoryProvider>();
    final match = inventory.findByBarcode(code);
    if (match == null) {
      PharmaToast.showError(context, 'No product found for barcode $code.');
      return;
    }

    setState(() {
      _selectedProductId = match.id;
      _medicineError = null;
    });
    PharmaToast.showSuccess(context, 'Selected ${match.displayTitle}.');
  }

  Future<void> _openMedicinePicker(List<ProductModel> products) async {
    final picked = await showModalBottomSheet<ProductModel>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTokens.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _MedicinePickerSheet(
        products: products,
        selectedProductId: _selectedProductId,
      ),
    );

    if (picked == null || !mounted) return;
    setState(() {
      _selectedProductId = picked.id;
      _medicineError = null;
    });
  }

  Future<void> _pickExpiryDate() async {
    final now = DateTime.now();
    final initial = _expiryDate ?? now.add(const Duration(days: 180));
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: DateTime(now.year + 10),
    );
    if (picked == null || !mounted) return;

    setState(() {
      _expiryDate = picked;
      _expiryError = _isStrictlyFutureDate(picked)
          ? null
          : 'Expiry date must be strictly in the future.';
    });
  }

  Future<void> _handleSubmit() async {
    final formValid = _formKey.currentState!.validate();
    final medicineErr =
        (_selectedProductId == null || _selectedProductId!.isEmpty)
        ? 'Select a medicine.'
        : null;

    String? dateErr;
    if (_expiryDate == null) {
      dateErr = 'Please select an expiry date.';
    } else if (!_isStrictlyFutureDate(_expiryDate!)) {
      dateErr = 'Expiry date must be strictly in the future.';
    }

    setState(() {
      _medicineError = medicineErr;
      _expiryError = dateErr;
    });

    if (!formValid || medicineErr != null || dateErr != null) return;

    final inventory = context.read<InventoryProvider>();
    final product = inventory.findById(_selectedProductId!);
    final qty = int.parse(_qtyController.text.trim());
    final cost = double.parse(_costController.text.trim());
    final batchNum = _batchController.text.trim();

    setState(() => _isSaving = true);
    try {
      await inventory.receiveBatchAsync(
        productId: _selectedProductId!,
        batchNumber: batchNum,
        expiryDate: _expiryDate!,
        quantity: qty,
        purchaseCost: cost,
      );
      if (!mounted) return;
      Navigator.of(context).pop();
      PharmaToast.showSuccess(
        context,
        'Received ${pluralize(qty, 'unit')} ($batchNum) for '
        '${product?.displayTitle ?? 'medicine'}.',
      );
    } catch (e) {
      if (mounted) {
        PharmaToast.showError(context, 'Failed to receive stock: $e');
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final inventory = context.watch<InventoryProvider>();
    final products = inventory.allProducts;

    if (_selectedProductId == null && products.isNotEmpty) {
      _selectedProductId = products.first.id;
    }

    final selectedProduct = _selectedProductId != null
        ? inventory.findById(_selectedProductId!)
        : null;

    final parsedQty = int.tryParse(_qtyController.text.trim()) ?? 0;
    final parsedCost = double.tryParse(_costController.text.trim()) ?? 0.0;
    final hasValuation = parsedQty > 0 && parsedCost > 0;
    final totalBatchValue = parsedQty * parsedCost;

    return Scaffold(
      backgroundColor: AppTokens.scaffoldBg,
      appBar: AppBar(
        backgroundColor: AppTokens.scaffoldBg,
        scrolledUnderElevation: 0,
        leading: const PharmaBackButton(),
        title: Text(
          'Receive Stock Batch',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppTokens.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          child: PharmaCard(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Inward Stock Entry',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppTokens.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Adds a tracked batch for FEFO allocation and COGS reporting',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: AppTokens.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Searchable Medicine Picker + Barcode Scan
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Medicine',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppTokens.textLabel,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        height: 50,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(
                            AppTokens.radiusInput,
                          ),
                          border: Border.all(
                            color: _medicineError != null
                                ? AppTokens.error
                                : AppTokens.inputBorder,
                            width: _medicineError != null ? 1.2 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: InkWell(
                                borderRadius: const BorderRadius.horizontal(
                                  left: Radius.circular(AppTokens.radiusInput),
                                ),
                                onTap: () => _openMedicinePicker(products),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.search_rounded,
                                        size: 20,
                                        color: AppTokens.textSecondary,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: selectedProduct == null
                                            ? Text(
                                                'Search or select medicine...',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: GoogleFonts.inter(
                                                  fontSize: 14,
                                                  color: AppTokens.textMuted,
                                                ),
                                              )
                                            : Row(
                                                children: [
                                                  Flexible(
                                                    child: Text(
                                                      selectedProduct
                                                          .displayTitle,
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: GoogleFonts.inter(
                                                        fontSize: 14,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: AppTokens
                                                            .textPrimary,
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 6),
                                                  Text(
                                                    '(${selectedProduct.sku})',
                                                    style: GoogleFonts.inter(
                                                      fontSize: 12.5,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                      color: AppTokens
                                                          .textSecondary,
                                                    ).tabular,
                                                  ),
                                                ],
                                              ),
                                      ),
                                      const SizedBox(width: 4),
                                      const Icon(
                                        Icons.keyboard_arrow_down_rounded,
                                        size: 20,
                                        color: AppTokens.textSecondary,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            Container(
                              width: 1,
                              height: 24,
                              color: AppTokens.border,
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                              ),
                              child: Tooltip(
                                message: 'Scan barcode',
                                child: Material(
                                  color: AppTokens.primarySoft,
                                  borderRadius: BorderRadius.circular(8),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(8),
                                    onTap: _scanMedicineBarcode,
                                    child: const SizedBox(
                                      width: 36,
                                      height: 36,
                                      child: Icon(
                                        Icons.qr_code_scanner_rounded,
                                        size: 18,
                                        color: AppTokens.primary,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (_medicineError != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          _medicineError!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            color: AppTokens.error,
                            height: 1.25,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 16),

                  PharmaTextField(
                    label: 'Batch Number',
                    controller: _batchController,
                    hintText: 'e.g. PND-309',
                    useTabularFigures: true,
                    textCapitalization: TextCapitalization.characters,
                    textInputAction: TextInputAction.next,
                    prefixIcon: const Icon(
                      Icons.qr_code_rounded,
                      size: 20,
                      color: AppTokens.textSecondary,
                    ),
                    validator: (value) {
                      if ((value ?? '').trim().isEmpty) {
                        return 'Batch number is required.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Expiry Date Picker matching PharmaTextField
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Expiry Date',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppTokens.textLabel,
                        ),
                      ),
                      const SizedBox(height: 6),
                      InkWell(
                        onTap: _pickExpiryDate,
                        borderRadius: BorderRadius.circular(
                          AppTokens.radiusInput,
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(
                              AppTokens.radiusInput,
                            ),
                            border: Border.all(
                              color: _expiryError != null
                                  ? AppTokens.error
                                  : AppTokens.inputBorder,
                              width: _expiryError != null ? 1.2 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.calendar_today_outlined,
                                size: 18,
                                color: AppTokens.textSecondary,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _expiryDate == null
                                      ? 'Select future expiry date'
                                      : CurrencyFormatter.formatDate(
                                          _expiryDate!,
                                        ),
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: _expiryDate == null
                                        ? AppTokens.textMuted
                                        : AppTokens.textPrimary,
                                  ).tabular,
                                ),
                              ),
                              const Icon(
                                Icons.keyboard_arrow_down_rounded,
                                size: 20,
                                color: AppTokens.textSecondary,
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (_expiryError != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          _expiryError!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            color: AppTokens.error,
                            height: 1.25,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 16),

                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: PharmaTextField(
                          label: 'Quantity Received',
                          controller: _qtyController,
                          hintText: 'e.g. 50',
                          suffixText: 'units',
                          useTabularFigures: true,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.next,
                          onChanged: (_) => setState(() {}),
                          validator: (value) {
                            final parsed = int.tryParse((value ?? '').trim());
                            if (parsed == null || parsed <= 0) {
                              return 'Enter qty > 0.';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: PharmaTextField(
                          label: 'Purchase Cost',
                          controller: _costController,
                          hintText: 'e.g. 150',
                          prefixBadge: 'Rs.',
                          useTabularFigures: true,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          textInputAction: TextInputAction.done,
                          onChanged: (_) => setState(() {}),
                          validator: (value) {
                            final parsed = double.tryParse(
                              (value ?? '').trim(),
                            );
                            if (parsed == null || parsed <= 0) {
                              return 'Enter cost > 0.';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),

                  // Live Batch Valuation Strip
                  AnimatedSize(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOut,
                    child: hasValuation
                        ? Padding(
                            padding: const EdgeInsets.only(top: 16),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 11,
                              ),
                              decoration: BoxDecoration(
                                color: AppTokens.scaffoldBg,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: AppTokens.border,
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Total Batch Value',
                                    style: GoogleFonts.inter(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w500,
                                      color: AppTokens.textSecondary,
                                    ),
                                  ),
                                  Text(
                                    CurrencyFormatter.formatPkr(
                                      totalBatchValue,
                                    ),
                                    style: GoogleFonts.inter(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppTokens.textPrimary,
                                    ).tabular,
                                  ),
                                ],
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),

                  const SizedBox(height: 20),

                  PharmaPrimaryButton(
                    label: 'Receive Stock & Update FEFO',
                    leadingIcon: Icons.verified_outlined,
                    trailingIcon: null,
                    isLoading: _isSaving,
                    onPressed: _handleSubmit,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MedicinePickerSheet extends StatefulWidget {
  const _MedicinePickerSheet({
    required this.products,
    required this.selectedProductId,
  });

  final List<ProductModel> products;
  final String? selectedProductId;

  @override
  State<_MedicinePickerSheet> createState() => _MedicinePickerSheetState();
}

class _MedicinePickerSheetState extends State<_MedicinePickerSheet> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _scanInSheet() async {
    final code = await BarcodeScannerSheet.show(context);
    if (code == null || !mounted) return;

    final match = widget.products.where(
      (p) => p.barcode.toLowerCase() == code.trim().toLowerCase(),
    );
    if (match.isEmpty) {
      PharmaToast.showError(context, 'No product found for barcode $code.');
      return;
    }
    Navigator.of(context).pop(match.first);
  }

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final filtered = widget.products.where((p) {
      if (q.isEmpty) return true;
      return p.name.toLowerCase().contains(q) ||
          p.strength.toLowerCase().contains(q) ||
          p.sku.toLowerCase().contains(q) ||
          p.barcode.toLowerCase().contains(q);
    }).toList();

    final maxHeight = MediaQuery.of(context).size.height * 0.78;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 12, 16, 16 + bottomInset),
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
                  'Select Medicine',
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
            const SizedBox(height: 8),

            // Search + Barcode Bar
            Container(
              height: 46,
              decoration: BoxDecoration(
                color: AppTokens.scaffoldBg,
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
                      autofocus: true,
                      onChanged: (val) => setState(() => _query = val),
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: AppTokens.textPrimary,
                      ),
                      cursorColor: AppTokens.primary,
                      decoration: InputDecoration(
                        hintText: 'Search by name, SKU, or barcode...',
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
                  if (_query.isNotEmpty)
                    IconButton(
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints.tightFor(
                        width: 32,
                        height: 32,
                      ),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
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
                        onTap: _scanInSheet,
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
            const SizedBox(height: 12),

            Flexible(
              child: filtered.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.symmetric(vertical: 28),
                      child: Text(
                        'No medicines match "$_query".',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                          fontSize: 13.5,
                          color: AppTokens.textSecondary,
                        ),
                      ),
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const Divider(
                        height: 1,
                        thickness: 1,
                        color: AppTokens.surfaceMuted,
                      ),
                      itemBuilder: (context, index) {
                        final product = filtered[index];
                        final isSelected =
                            product.id == widget.selectedProductId;
                        return InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () => Navigator.of(context).pop(product),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 10,
                            ),
                            child: Row(
                              children: [
                                PharmaMedAvatar(
                                  dosageForm: product.dosageForm,
                                  size: 38,
                                  borderRadius: 9,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        product.displayTitle,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w600,
                                          color: AppTokens.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${product.dosageForm} • ${product.sku} • '
                                        '${pluralize(product.totalUsableStock, 'unit')}',
                                        style: GoogleFonts.inter(
                                          fontSize: 12,
                                          color: AppTokens.textSecondary,
                                        ).tabular,
                                      ),
                                    ],
                                  ),
                                ),
                                if (isSelected)
                                  const Icon(
                                    Icons.check_circle_rounded,
                                    size: 20,
                                    color: AppTokens.primary,
                                  ),
                              ],
                            ),
                          ),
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
