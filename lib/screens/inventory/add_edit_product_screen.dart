import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_tokens.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/pharma_app_bar.dart';
import '../../core/widgets/pharma_card.dart';
import '../../core/widgets/pharma_dropdown_field.dart';
import '../../core/widgets/pharma_primary_button.dart';
import '../../core/widgets/pharma_text_field.dart';
import '../../core/widgets/pharma_toast.dart';
import '../../models/product_model.dart';
import '../../providers/inventory_provider.dart';
import '../../widgets/barcode_scanner_sheet.dart';

/// Owner-only form for creating or editing a medicine catalog entry.
class AddEditProductScreen extends StatefulWidget {
  const AddEditProductScreen({super.key, this.existingProduct});

  final ProductModel? existingProduct;

  @override
  State<AddEditProductScreen> createState() => _AddEditProductScreenState();
}

class _AddEditProductScreenState extends State<AddEditProductScreen> {
  static const List<String> _dosageForms = [
    'Tablet',
    'Capsule',
    'Syrup',
    'Injection',
    'Cream',
    'Drops',
  ];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _strengthController;
  late final TextEditingController _priceController;
  late final TextEditingController _thresholdController;
  late final TextEditingController _barcodeController;
  late String _dosageForm;
  bool _isSaving = false;

  bool get _isEditing => widget.existingProduct != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingProduct;
    _nameController = TextEditingController(text: existing?.name ?? '');
    _strengthController = TextEditingController(text: existing?.strength ?? '');
    _priceController = TextEditingController(
      text: existing != null ? existing.sellingPrice.toStringAsFixed(0) : '',
    );
    _thresholdController = TextEditingController(
      text: existing != null ? existing.lowStockThreshold.toString() : '15',
    );
    _barcodeController = TextEditingController(text: existing?.barcode ?? '');
    _dosageForm = _dosageForms.contains(existing?.dosageForm)
        ? existing!.dosageForm
        : _dosageForms.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _strengthController.dispose();
    _priceController.dispose();
    _thresholdController.dispose();
    _barcodeController.dispose();
    super.dispose();
  }

  Future<void> _scanBarcode() async {
    final code = await BarcodeScannerSheet.show(context);
    if (code != null && mounted) {
      setState(() {
        _barcodeController.text = code;
      });
    }
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    final inventory = context.read<InventoryProvider>();
    final sellingPrice = double.parse(_priceController.text.trim());
    final threshold = int.parse(_thresholdController.text.trim());

    setState(() => _isSaving = true);
    try {
      if (_isEditing) {
        final updated = widget.existingProduct!.copyWith(
          name: _nameController.text.trim(),
          strength: _strengthController.text.trim(),
          dosageForm: _dosageForm,
          sellingPrice: sellingPrice,
          lowStockThreshold: threshold,
          barcode: _barcodeController.text.trim(),
        );
        await inventory.updateProductAsync(updated);
        if (!mounted) return;
        Navigator.of(context).pop();
        PharmaToast.showSuccess(context, '${updated.displayTitle} updated.');
      } else {
        final sku = inventory.generateNextSku();
        final created = ProductModel(
          id: 'prod-${DateTime.now().millisecondsSinceEpoch}',
          sku: sku,
          name: _nameController.text.trim(),
          strength: _strengthController.text.trim(),
          dosageForm: _dosageForm,
          barcode: _barcodeController.text.trim(),
          sellingPrice: sellingPrice,
          lowStockThreshold: threshold,
          totalUsableStock: 0,
          activeBatchCount: 0,
        );
        await inventory.addProductAsync(created);
        if (!mounted) return;
        Navigator.of(context).pop();
        PharmaToast.showSuccess(
          context,
          '${created.displayTitle} ($sku) added to catalog.',
        );
      }
    } catch (e) {
      if (mounted) {
        PharmaToast.showError(context, 'Failed to save medicine: $e');
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final inventory = context.watch<InventoryProvider>();
    final displaySku =
        widget.existingProduct?.sku ?? inventory.generateNextSku();

    return Scaffold(
      backgroundColor: AppTokens.scaffoldBg,
      appBar: AppBar(
        backgroundColor: AppTokens.scaffoldBg,
        scrolledUnderElevation: 0,
        leading: const PharmaBackButton(),
        title: Text(
          _isEditing ? 'Edit Medicine' : 'Add Medicine',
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _isEditing ? 'Update Catalog Item' : 'New Catalog Item',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppTokens.textPrimary,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppTokens.primarySoft,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: const Color(0xFFA7F3D0),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          displaySku,
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppTokens.primary,
                          ).tabular,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  PharmaTextField(
                    label: 'Medicine Name',
                    controller: _nameController,
                    hintText: 'e.g. Panadol',
                    textInputAction: TextInputAction.next,
                    textCapitalization: TextCapitalization.words,
                    prefixIcon: const Icon(
                      Icons.medication_outlined,
                      size: 20,
                      color: AppTokens.textSecondary,
                    ),
                    validator: (value) {
                      if ((value ?? '').trim().isEmpty) {
                        return 'Medicine name is required.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: PharmaTextField(
                          label: 'Strength',
                          controller: _strengthController,
                          hintText: 'e.g. 500mg',
                          textInputAction: TextInputAction.next,
                          validator: (value) {
                            if ((value ?? '').trim().isEmpty) {
                              return 'Strength is required.';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: PharmaDropdownField<String>(
                          label: 'Dosage Form',
                          value: _dosageForm,
                          items: _dosageForms
                              .map(
                                (form) => DropdownMenuItem<String>(
                                  value: form,
                                  child: Text(form),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _dosageForm = value);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: PharmaTextField(
                          label: 'Selling Price',
                          controller: _priceController,
                          hintText: 'e.g. 200',
                          prefixBadge: 'Rs.',
                          useTabularFigures: true,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          textInputAction: TextInputAction.next,
                          validator: (value) {
                            final parsed = double.tryParse(
                              (value ?? '').trim(),
                            );
                            if (parsed == null || parsed <= 0) {
                              return 'Enter price > 0.';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: PharmaTextField(
                          label: 'Low-Stock Alert',
                          controller: _thresholdController,
                          hintText: 'e.g. 15',
                          suffixText: 'units',
                          useTabularFigures: true,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.next,
                          validator: (value) {
                            final parsed = int.tryParse((value ?? '').trim());
                            if (parsed == null || parsed < 0) {
                              return 'Enter integer >= 0.';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  PharmaTextField(
                    label: 'Barcode (Optional)',
                    controller: _barcodeController,
                    hintText: 'Scan or enter GTIN barcode',
                    useTabularFigures: true,
                    textInputAction: TextInputAction.done,
                    prefixIcon: const Icon(
                      Icons.qr_code_2_rounded,
                      size: 20,
                      color: AppTokens.textSecondary,
                    ),
                    suffixIcon: Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: Material(
                        color: AppTokens.primarySoft,
                        borderRadius: BorderRadius.circular(8),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: _scanBarcode,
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
                  const SizedBox(height: 24),

                  PharmaPrimaryButton(
                    label: _isEditing ? 'Save Changes' : 'Save Medicine',
                    leadingIcon: Icons.check_circle_outline_rounded,
                    trailingIcon: null,
                    isLoading: _isSaving,
                    onPressed: _handleSave,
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
