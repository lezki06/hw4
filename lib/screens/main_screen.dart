import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/product_provider.dart';
import '../theme/app_theme.dart';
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
          icon: Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: AppTheme.crimsonSoftTint,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.search_off_rounded,
              color: AppTheme.crimsonPrimary,
              size: 28,
            ),
          ),
          title: const Text(
            'Product Not Found',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: const Text(
            'Product not found. Would you like to add a new product?',
            textAlign: TextAlign.center,
          ),
          actions: [
            TextButton(
              key: const ValueKey('not_found_cancel_button'),
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton.icon(
              key: const ValueKey('not_found_add_button'),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add Product'),
            ),
          ],
        );
      },
    );

    if (shouldAdd == true && mounted) {
      await _openAddProductForm(initialBarcode: searchedBarcode);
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
      if (!(await _existsInProvider(provider, item.barcodeNo))) {
        await provider.addProduct(item);
      }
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

  Future<bool> _existsInProvider(
    ProductProvider provider,
    String barcode,
  ) async {
    return provider.products.any((p) => p.barcodeNo == barcode);
  }

  void _clearSearch() {
    _barcodeController.clear();
    context.read<ProductProvider>().clearSearch();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isCompactHeader = screenWidth < 430;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 64,
        titleSpacing: 16,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.ivorySurface.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.qr_code_scanner_rounded,
                size: 22,
                color: AppTheme.ivorySurface,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    isCompactHeader
                        ? 'Store Barcode'
                        : 'Store Product & Barcode Query',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.2,
                    ),
                  ),
                  Text(
                    'Inventory & Price Lookup',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: AppTheme.ivorySurface.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: FilledButton.icon(
              key: const ValueKey('appbar_add_product_button'),
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.ivorySurface,
                foregroundColor: AppTheme.crimsonDark,
                padding: EdgeInsets.symmetric(
                  horizontal: isCompactHeader ? 12 : 16,
                  vertical: 10,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () => _openAddProductForm(),
              icon: const Icon(Icons.add_rounded, size: 19),
              label: Text(isCompactHeader ? 'Add' : 'Add Product'),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1220),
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
        ),
      ),
    );
  }

  Widget _buildSearchSection(BuildContext context) {
    return Consumer<ProductProvider>(
      builder: (context, provider, _) {
        final hasActiveHighlight = provider.highlightedBarcode != null;

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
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
                        hintText: 'Scan or type barcode (e.g. 8690001001)',
                        prefixIcon: const Icon(Icons.qr_code_2_rounded),
                        isDense: true,
                        suffixIcon: _barcodeController.text.isNotEmpty
                            ? IconButton(
                                tooltip: 'Clear input',
                                onPressed: _clearSearch,
                                icon: const Icon(Icons.close_rounded),
                              )
                            : null,
                      ),
                    );

                    final searchButton = SizedBox(
                      height: 48,
                      child: FilledButton.icon(
                        key: const ValueKey('barcode_search_button'),
                        onPressed: _handleSearch,
                        icon: const Icon(Icons.search_rounded),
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
                AnimatedSize(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOutCubic,
                  child: hasActiveHighlight &&
                          provider.highlightedProduct != null
                      ? Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.crimsonSoftTint,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: AppTheme.crimsonSoftBorder,
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.verified_rounded,
                                  size: 18,
                                  color: AppTheme.crimsonPrimary,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Highlighted match: ${provider.highlightedProduct!.productName} '
                                    '(${provider.highlightedProduct!.barcodeNo})',
                                    style: const TextStyle(
                                      color: AppTheme.crimsonDark,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                ),
                                TextButton(
                                  onPressed: _clearSearch,
                                  child: const Text('Clear Highlight'),
                                ),
                              ],
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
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
                padding: const EdgeInsets.all(30),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: const BoxDecoration(
                        color: AppTheme.crimsonSoftTint,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.inventory_2_outlined,
                        size: 42,
                        color: AppTheme.crimsonPrimary,
                      ),
                    ),
                    const SizedBox(height: 14),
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
                      style: TextStyle(color: AppTheme.mutedInk),
                    ),
                    const SizedBox(height: 18),
                    Wrap(
                      spacing: 12,
                      runSpacing: 10,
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

        final categoryCount = items.map((e) => e.category.toLowerCase()).toSet().length;
        final trackedStockCount = items.where((e) => e.stockInfo != null).length;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 10, left: 2, right: 2),
              child: Wrap(
                spacing: 10,
                runSpacing: 8,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 4,
                        height: 20,
                        decoration: BoxDecoration(
                          color: AppTheme.crimsonPrimary,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Products (${items.length})',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppTheme.charcoalInk,
                        ),
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      _SummaryBadge(
                        icon: Icons.category_outlined,
                        label: '$categoryCount Categories',
                      ),
                      _SummaryBadge(
                        icon: Icons.inventory_2_outlined,
                        label: '$trackedStockCount Stock Tracked',
                      ),
                    ],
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

class _SummaryBadge extends StatelessWidget {
  final IconData icon;
  final String label;

  const _SummaryBadge({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppTheme.ivorySurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.warmBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppTheme.crimsonPrimary),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppTheme.mutedInk,
            ),
          ),
        ],
      ),
    );
  }
}
