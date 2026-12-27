import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/product_provider.dart';
import '../widgets/delete_confirm_dialog.dart';
import '../widgets/product_form_dialog.dart';
import '../widgets/product_grid.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final TextEditingController _barcodeController = TextEditingController();

  @override
  void dispose() {
    _barcodeController.dispose();
    super.dispose();
  }

  Future<void> _handleSearch() async {
    final query = _barcodeController.text.trim();
    final provider = context.read<ProductProvider>();

    if (query.isEmpty) {
      provider.clearSearch();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Please enter a barcode number to search.'),
          ),
        );
      return;
    }

    final foundProduct = await provider.searchByBarcode(query);
    if (!mounted) return;

    if (foundProduct != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Product found: ${foundProduct.productName} (${foundProduct.barcodeNo})',
            ),
          ),
        );
    } else {
      await _showProductNotFoundDialog(query);
    }
  }

  Future<void> _showProductNotFoundDialog(String searchedBarcode) async {
    final shouldAdd = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Product Not Found'),
          content: const Text(
            'Product not found. Would you like to add a new product?',
          ),
          actions: [
            TextButton(
              key: const ValueKey('not_found_cancel_button'),
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              key: const ValueKey('not_found_add_button'),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Add Product'),
            ),
          ],
        );
      },
    );

    if (shouldAdd == true && mounted) {
      _openAddProductForm(initialBarcode: searchedBarcode);
    }
  }

  Future<void> _openAddProductForm({String? initialBarcode}) async {
    final addedProduct = await ProductFormDialog.show(
      context,
      initialBarcode: initialBarcode,
    );

    if (addedProduct != null && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Product "${addedProduct.productName}" added successfully.',
            ),
          ),
        );
    }
  }

  Future<void> _openEditProductForm(Product product) async {
    final updatedProduct = await ProductFormDialog.show(
      context,
      existingProduct: product,
    );

    if (updatedProduct != null && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Product "${updatedProduct.productName}" updated successfully.',
            ),
          ),
        );
    }
  }

  Future<void> _confirmDeleteProduct(Product product) async {
    final confirmed = await DeleteConfirmDialog.show(context, product);
    if (!confirmed || !mounted) return;

    try {
      await context.read<ProductProvider>().deleteProduct(product.barcodeNo);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Product "${product.productName}" deleted successfully.',
            ),
          ),
        );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Failed to delete product: $e')),
        );
    }
  }

  Future<void> _loadSampleProducts() async {
    final provider = context.read<ProductProvider>();
    final samples = [
      Product(
        barcodeNo: '8690001001',
        productName: 'Organic Whole Milk 1L',
        category: 'Dairy',
        unitPrice: 35.0,
        taxRate: 10,
        price: Product.calculatePrice(35.0, 10),
        stockInfo: 42,
      ),
      Product(
        barcodeNo: '8690001002',
        productName: 'Filter Coffee 250g',
        category: 'Beverages',
        unitPrice: 160.0,
        taxRate: 10,
        price: Product.calculatePrice(160.0, 10),
        stockInfo: 18,
      ),
      Product(
        barcodeNo: '8690001003',
        productName: 'Dark Chocolate 80g',
        category: 'Snacks',
        unitPrice: 40.0,
        taxRate: 10,
        price: Product.calculatePrice(40.0, 10),
        stockInfo: null,
      ),
    ];

    for (final item in samples) {
      await provider.addProduct(item);
    }
    provider.clearSearch();

    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Sample products added to SQLite database.'),
        ),
      );
  }

  void _clearSearch() {
    _barcodeController.clear();
    context.read<ProductProvider>().clearSearch();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Store Product & Barcode Query'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton.tonalIcon(
              key: const ValueKey('appbar_add_product_button'),
              onPressed: () => _openAddProductForm(),
              icon: const Icon(Icons.add),
              label: const Text('Add Product'),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildSearchSection(context),
              const SizedBox(height: 16),
              Expanded(child: _buildProductsArea(context)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchSection(BuildContext context) {
    return Consumer<ProductProvider>(
      builder: (context, provider, _) {
        final hasActiveHighlight = provider.highlightedBarcode != null;

        return Card(
          elevation: 1,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isNarrow = constraints.maxWidth < 500;
                    final textField = TextField(
                      key: const ValueKey('barcode_search_field'),
                      controller: _barcodeController,
                      textInputAction: TextInputAction.search,
                      onChanged: (_) => setState(() {}),
                      onSubmitted: (_) => _handleSearch(),
                      decoration: InputDecoration(
                        labelText: 'Barcode Number',
                        hintText: 'Enter barcode number (e.g. 8690001001)',
                        prefixIcon: const Icon(Icons.qr_code),
                        border: const OutlineInputBorder(),
                        isDense: true,
                        suffixIcon: _barcodeController.text.isNotEmpty
                            ? IconButton(
                                tooltip: 'Clear input',
                                onPressed: _clearSearch,
                                icon: const Icon(Icons.clear),
                              )
                            : null,
                      ),
                    );

                    final searchButton = SizedBox(
                      height: 48,
                      child: FilledButton.icon(
                        key: const ValueKey('barcode_search_button'),
                        onPressed: _handleSearch,
                        icon: const Icon(Icons.search),
                        label: const Text('Search'),
                      ),
                    );

                    if (isNarrow) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          textField,
                          const SizedBox(height: 10),
                          searchButton,
                        ],
                      );
                    }

                    return Row(
                      children: [
                        Expanded(child: textField),
                        const SizedBox(width: 12),
                        searchButton,
                      ],
                    );
                  },
                ),
                if (hasActiveHighlight && provider.highlightedProduct != null) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(
                        Icons.check_circle_outline,
                        size: 18,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Highlighted match: ${provider.highlightedProduct!.productName} '
                          '(${provider.highlightedProduct!.barcodeNo})',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: _clearSearch,
                        child: const Text('Clear Highlight'),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProductsArea(BuildContext context) {
    return Consumer<ProductProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (provider.errorMessage != null) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 48,
                  color: Theme.of(context).colorScheme.error,
                ),
                const SizedBox(height: 12),
                Text(provider.errorMessage!, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: provider.loadProducts,
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        final items = provider.displayedProducts;
        if (items.isEmpty) {
          return Center(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.inventory_2_outlined,
                      size: 52,
                      color: Theme.of(context).colorScheme.outline,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No products registered yet',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Search a barcode above or add products to get started.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: [
                        FilledButton.icon(
                          onPressed: () => _openAddProductForm(),
                          icon: const Icon(Icons.add),
                          label: const Text('Add New Product'),
                        ),
                        OutlinedButton.icon(
                          key: const ValueKey('load_sample_products_button'),
                          onPressed: _loadSampleProducts,
                          icon: const Icon(Icons.dataset_outlined),
                          label: const Text('Load Sample Products'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 8, left: 4, right: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Products (${items.length})',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ProductGrid(
                products: items,
                highlightedBarcode: provider.highlightedBarcode,
                onEdit: _openEditProductForm,
                onDelete: _confirmDeleteProduct,
              ),
            ),
          ],
        );
      },
    );
  }
}
