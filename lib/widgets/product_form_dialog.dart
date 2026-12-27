import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../database/product_dao.dart';
import '../models/product.dart';
import '../providers/product_provider.dart';

class ProductFormDialog extends StatefulWidget {
  /// When non-null, the form runs in **Edit** mode for [existingProduct].
  /// When null, the form runs in **Add** mode.
  final Product? existingProduct;

  /// Optional pre-filled barcode when opening **Add** mode from a search query.
  final String? initialBarcode;

  const ProductFormDialog({
    super.key,
    this.existingProduct,
    this.initialBarcode,
  });

  bool get isEditMode => existingProduct != null;

  static Future<Product?> show(
    BuildContext context, {
    Product? existingProduct,
    String? initialBarcode,
  }) {
    return showDialog<Product>(
      context: context,
      barrierDismissible: false,
      builder: (_) => ProductFormDialog(
        existingProduct: existingProduct,
        initialBarcode: initialBarcode,
      ),
    );
  }

  @override
  State<ProductFormDialog> createState() => _ProductFormDialogState();
}

class _ProductFormDialogState extends State<ProductFormDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _barcodeController;
  late final TextEditingController _nameController;
  late final TextEditingController _categoryController;
  late final TextEditingController _unitPriceController;
  late final TextEditingController _taxRateController;
  late final TextEditingController _priceController;
  late final TextEditingController _stockController;

  bool _isSaving = false;
  String? _duplicateBarcodeError;
  String? _submitErrorMessage;

  @override
  void initState() {
    super.initState();
    final product = widget.existingProduct;

    _barcodeController = TextEditingController(
      text: product?.barcodeNo ?? (widget.initialBarcode?.trim() ?? ''),
    );
    _nameController = TextEditingController(text: product?.productName ?? '');
    _categoryController = TextEditingController(text: product?.category ?? '');
    _unitPriceController = TextEditingController(
      text: product != null ? product.unitPrice.toStringAsFixed(2) : '',
    );
    _taxRateController = TextEditingController(
      text: product != null ? product.taxRate.toString() : '10',
    );
    _priceController = TextEditingController(
      text: product != null ? product.price.toStringAsFixed(2) : '',
    );
    _stockController = TextEditingController(
      text: product?.stockInfo != null ? product!.stockInfo.toString() : '',
    );

    _unitPriceController.addListener(_recalculatePrice);
    _taxRateController.addListener(_recalculatePrice);
  }

  @override
  void dispose() {
    _unitPriceController.removeListener(_recalculatePrice);
    _taxRateController.removeListener(_recalculatePrice);
    _barcodeController.dispose();
    _nameController.dispose();
    _categoryController.dispose();
    _unitPriceController.dispose();
    _taxRateController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  double? _parseDouble(String raw) {
    final normalized = raw.trim().replaceAll(',', '.');
    if (normalized.isEmpty) return null;
    return double.tryParse(normalized);
  }

  void _recalculatePrice() {
    final unitPrice = _parseDouble(_unitPriceController.text);
    final taxRate = int.tryParse(_taxRateController.text.trim());

    if (unitPrice != null &&
        unitPrice >= 0 &&
        taxRate != null &&
        taxRate >= 0) {
      final calculated = Product.calculatePrice(unitPrice, taxRate);
      final formatted = calculated.toStringAsFixed(2);
      if (_priceController.text != formatted) {
        _priceController.text = formatted;
      }
    }
  }

  Future<void> _handleSave() async {
    setState(() {
      _duplicateBarcodeError = null;
      _submitErrorMessage = null;
    });

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final barcode = _barcodeController.text.trim();
    final name = _nameController.text.trim();
    final category = _categoryController.text.trim();
    final unitPrice = _parseDouble(_unitPriceController.text)!;
    final taxRate = int.parse(_taxRateController.text.trim());
    final price = _parseDouble(_priceController.text)!;
    final stockText = _stockController.text.trim();
    final int? stockInfo = stockText.isEmpty ? null : int.parse(stockText);

    final product = Product(
      barcodeNo: barcode,
      productName: name,
      category: category,
      unitPrice: unitPrice,
      taxRate: taxRate,
      price: price,
      stockInfo: stockInfo,
    );

    setState(() => _isSaving = true);

    try {
      final provider = context.read<ProductProvider>();
      if (widget.isEditMode) {
        await provider.updateProduct(product);
      } else {
        await provider.addProduct(product);
      }

      if (!mounted) return;
      Navigator.of(context).pop(product);
    } on DuplicateBarcodeException {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _duplicateBarcodeError =
            'A product with barcode "$barcode" already exists.';
      });
      _formKey.currentState!.validate();
    } on ProductValidationException catch (e) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _submitErrorMessage = e.message;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _submitErrorMessage = 'Failed to save product: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.isEditMode;
    final colorScheme = Theme.of(context).colorScheme;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        isEdit ? Icons.edit_note : Icons.add_box_outlined,
                        color: colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        isEdit ? 'Edit Product' : 'Add New Product',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 22),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.only(top: 4, bottom: 4),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (_submitErrorMessage != null) ...[
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: colorScheme.errorContainer,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              _submitErrorMessage!,
                              style: TextStyle(
                                color: colorScheme.onErrorContainer,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        TextFormField(
                          key: const ValueKey('form_barcode_field'),
                          controller: _barcodeController,
                          readOnly: isEdit,
                          enabled: !_isSaving,
                          onChanged: (_) {
                            if (_duplicateBarcodeError != null) {
                              setState(() => _duplicateBarcodeError = null);
                            }
                          },
                          decoration: InputDecoration(
                            labelText: 'Barcode Number *',
                            hintText: 'e.g. 8690001001',
                            prefixIcon: Icon(
                              isEdit ? Icons.lock_outline : Icons.qr_code,
                            ),
                            helperText: isEdit
                                ? 'Barcode (primary key) cannot be modified'
                                : null,
                            border: const OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Barcode number is required.';
                            }
                            if (_duplicateBarcodeError != null) {
                              return _duplicateBarcodeError;
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          key: const ValueKey('form_name_field'),
                          controller: _nameController,
                          enabled: !_isSaving,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                            labelText: 'Product Name *',
                            hintText: 'e.g. Organic Whole Milk 1L',
                            prefixIcon: Icon(Icons.shopping_bag_outlined),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Product name is required.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          key: const ValueKey('form_category_field'),
                          controller: _categoryController,
                          enabled: !_isSaving,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                            labelText: 'Category *',
                            hintText: 'e.g. Dairy, Beverages, Snacks',
                            prefixIcon: Icon(Icons.category_outlined),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Category is required.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final isNarrow = constraints.maxWidth < 360;
                            final unitPriceField = TextFormField(
                              key: const ValueKey('form_unit_price_field'),
                              controller: _unitPriceController,
                              enabled: !_isSaving,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              decoration: const InputDecoration(
                                labelText: 'Unit Price *',
                                hintText: '0.00',
                                prefixText: '₺ ',
                                border: OutlineInputBorder(),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Unit price is required.';
                                }
                                final parsed = _parseDouble(value);
                                if (parsed == null) {
                                  return 'Enter a valid number.';
                                }
                                if (parsed < 0) {
                                  return 'Unit price cannot be negative.';
                                }
                                return null;
                              },
                            );

                            final taxRateField = TextFormField(
                              key: const ValueKey('form_tax_rate_field'),
                              controller: _taxRateController,
                              enabled: !_isSaving,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Tax Rate (%) *',
                                hintText: '10',
                                suffixText: '%',
                                border: OutlineInputBorder(),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Tax rate is required.';
                                }
                                final parsed = int.tryParse(value.trim());
                                if (parsed == null) {
                                  return 'Enter a whole number.';
                                }
                                if (parsed < 0) {
                                  return 'Tax rate cannot be negative.';
                                }
                                return null;
                              },
                            );

                            if (isNarrow) {
                              return Column(
                                children: [
                                  unitPriceField,
                                  const SizedBox(height: 12),
                                  taxRateField,
                                ],
                              );
                            }

                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: unitPriceField),
                                const SizedBox(width: 12),
                                Expanded(child: taxRateField),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          key: const ValueKey('form_price_field'),
                          controller: _priceController,
                          enabled: !_isSaving,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Total Price (with Tax) *',
                            hintText: '0.00',
                            prefixText: '₺ ',
                            helperText:
                                'Automatically calculated from Unit Price & Tax Rate',
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Total price is required.';
                            }
                            final parsed = _parseDouble(value);
                            if (parsed == null) {
                              return 'Enter a valid number.';
                            }
                            if (parsed < 0) {
                              return 'Price cannot be negative.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          key: const ValueKey('form_stock_field'),
                          controller: _stockController,
                          enabled: !_isSaving,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Stock Info (Optional)',
                            hintText: 'Leave empty if not specified',
                            prefixIcon: Icon(Icons.inventory_outlined),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return null; // StockInfo is optional (nullable)
                            }
                            final parsed = int.tryParse(value.trim());
                            if (parsed == null) {
                              return 'Stock must be a whole number.';
                            }
                            if (parsed < 0) {
                              return 'Stock cannot be negative.';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      key: const ValueKey('form_cancel_button'),
                      onPressed: _isSaving
                          ? null
                          : () => Navigator.of(context).pop(),
                      child: const Text('Cancel'),
                    ),
                    const SizedBox(width: 10),
                    FilledButton.icon(
                      key: const ValueKey('form_save_button'),
                      onPressed: _isSaving ? null : _handleSave,
                      icon: _isSaving
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.save_outlined),
                      label: const Text('Save'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
