import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/product.dart';
import '../theme/app_theme.dart';

class ProductGrid extends StatelessWidget {
  final List<Product> products;
  final String? highlightedBarcode;
  final ValueChanged<Product> onEdit;
  final ValueChanged<Product> onDelete;

  const ProductGrid({
    super.key,
    required this.products,
    required this.highlightedBarcode,
    required this.onEdit,
    required this.onDelete,
  });

  String _formatCurrency(double value) => '₺${value.toStringAsFixed(2)}';

  String _formatStock(int? stockInfo) =>
      stockInfo == null ? 'Not specified' : stockInfo.toString();

  Future<void> _copyBarcode(BuildContext context, String barcode) async {
    await Clipboard.setData(ClipboardData(text: barcode));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Barcode copied: $barcode'),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 880) {
          return _buildDesktopDataTable(context, constraints.maxWidth);
        }
        return _buildMobileCardList(context);
      },
    );
  }

  Widget _buildDesktopDataTable(BuildContext context, double maxWidth) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: maxWidth - 2),
            child: DataTable(
              showCheckboxColumn: false,
              columnSpacing: 22,
              horizontalMargin: 18,
              headingRowHeight: 48,
              dataRowMinHeight: 54,
              dataRowMaxHeight: 60,
              headingTextStyle: const TextStyle(
                fontWeight: FontWeight.w700,
                color: AppTheme.crimsonDark,
                fontSize: 13,
              ),
              headingRowColor: const WidgetStatePropertyAll(
                AppTheme.warmCream,
              ),
              columns: const [
                DataColumn(label: Text('Barcode')),
                DataColumn(label: Text('Product Name')),
                DataColumn(label: Text('Category')),
                DataColumn(label: Text('Unit Price'), numeric: true),
                DataColumn(label: Text('Tax (%)'), numeric: true),
                DataColumn(label: Text('Price'), numeric: true),
                DataColumn(label: Text('Stock'), numeric: true),
                DataColumn(label: Text('Actions')),
              ],
              rows: products.map((product) {
                final isHighlighted =
                    highlightedBarcode != null &&
                    product.barcodeNo == highlightedBarcode;

                return DataRow(
                  key: ValueKey('row_${product.barcodeNo}'),
                  selected: isHighlighted,
                  color: WidgetStateProperty.resolveWith((states) {
                    if (isHighlighted) {
                      return AppTheme.crimsonSoftTint;
                    }
                    return null;
                  }),
                  cells: [
                    DataCell(
                      InkWell(
                        borderRadius: BorderRadius.circular(6),
                        onTap: () => _copyBarcode(context, product.barcodeNo),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 4,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 250),
                                child: isHighlighted
                                    ? Padding(
                                        key: const ValueKey('match_badge'),
                                        padding: const EdgeInsets.only(
                                          right: 8,
                                        ),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppTheme.crimsonPrimary,
                                            borderRadius: BorderRadius.circular(
                                              4,
                                            ),
                                          ),
                                          child: const Text(
                                            'MATCH',
                                            style: TextStyle(
                                              color: AppTheme.ivorySurface,
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      )
                                    : const SizedBox.shrink(
                                        key: ValueKey('no_match_badge'),
                                      ),
                              ),
                              Text(
                                product.barcodeNo,
                                style: TextStyle(
                                  fontWeight: isHighlighted
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: isHighlighted
                                      ? AppTheme.crimsonDark
                                      : AppTheme.charcoalInk,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Icon(
                                Icons.copy_rounded,
                                size: 14,
                                color: AppTheme.mutedInk.withValues(alpha: 0.7),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    DataCell(
                      Text(
                        product.productName,
                        style: TextStyle(
                          fontWeight: isHighlighted
                              ? FontWeight.w700
                              : FontWeight.w600,
                        ),
                      ),
                    ),
                    DataCell(
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.offWhiteBackground,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppTheme.warmBorder),
                        ),
                        child: Text(
                          product.category,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                    DataCell(Text(_formatCurrency(product.unitPrice))),
                    DataCell(Text('%${product.taxRate}')),
                    DataCell(
                      Text(
                        _formatCurrency(product.price),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppTheme.crimsonPrimary,
                        ),
                      ),
                    ),
                    DataCell(_buildStockBadge(product.stockInfo)),
                    DataCell(
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            key: ValueKey('edit_${product.barcodeNo}'),
                            tooltip: 'Edit Product',
                            icon: const Icon(
                              Icons.edit_outlined,
                              color: AppTheme.charcoalInk,
                              size: 20,
                            ),
                            onPressed: () => onEdit(product),
                          ),
                          IconButton(
                            key: ValueKey('delete_${product.barcodeNo}'),
                            tooltip: 'Delete Product',
                            icon: const Icon(
                              Icons.delete_outline,
                              color: AppTheme.dangerRed,
                              size: 20,
                            ),
                            onPressed: () => onDelete(product),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStockBadge(int? stockInfo) {
    if (stockInfo == null) {
      return const Text(
        'Not specified',
        style: TextStyle(
          fontStyle: FontStyle.italic,
          color: AppTheme.mutedInk,
          fontSize: 12.5,
        ),
      );
    }

    final isOut = stockInfo == 0;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: isOut ? AppTheme.crimsonSoftTint : AppTheme.warmCream,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        stockInfo.toString(),
        style: TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 12.5,
          color: isOut ? AppTheme.crimsonPrimary : AppTheme.charcoalInk,
        ),
      ),
    );
  }

  Widget _buildMobileCardList(BuildContext context) {
    return ListView.separated(
      itemCount: products.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final product = products[index];
        final isHighlighted =
            highlightedBarcode != null &&
            product.barcodeNo == highlightedBarcode;

        return AnimatedContainer(
          key: ValueKey('card_${product.barcodeNo}'),
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            color: isHighlighted
                ? AppTheme.crimsonSoftTint
                : AppTheme.ivorySurface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isHighlighted
                  ? AppTheme.crimsonPrimary
                  : AppTheme.warmBorder,
              width: isHighlighted ? 2.0 : 1.0,
            ),
            boxShadow: isHighlighted
                ? [
                    BoxShadow(
                      color: AppTheme.crimsonPrimary.withValues(alpha: 0.14),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : const [],
          ),
          child: Padding(
            padding: const EdgeInsets.all(15),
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
                            product.productName,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.charcoalInk,
                                ),
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              ActionChip(
                                tooltip: 'Tap to copy barcode',
                                onPressed: () =>
                                    _copyBarcode(context, product.barcodeNo),
                                avatar: const Icon(
                                  Icons.copy_rounded,
                                  size: 14,
                                  color: AppTheme.crimsonPrimary,
                                ),
                                label: Text('Barcode: ${product.barcodeNo}'),
                                visualDensity: VisualDensity.compact,
                              ),
                              Chip(
                                label: Text(product.category),
                                backgroundColor: AppTheme.warmCream,
                                visualDensity: VisualDensity.compact,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 260),
                      transitionBuilder: (child, animation) =>
                          ScaleTransition(scale: animation, child: child),
                      child: isHighlighted
                          ? Container(
                              key: const ValueKey('mobile_match_badge'),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.crimsonPrimary,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                'MATCH',
                                style: TextStyle(
                                  color: AppTheme.ivorySurface,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.4,
                                ),
                              ),
                            )
                          : const SizedBox.shrink(
                              key: ValueKey('mobile_no_match'),
                            ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 320),
                  curve: Curves.easeOutCubic,
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isHighlighted
                        ? AppTheme.ivorySurface
                        : AppTheme.offWhiteBackground,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppTheme.warmBorder),
                  ),
                  child: Wrap(
                    spacing: 20,
                    runSpacing: 10,
                    children: [
                      _InfoTile(
                        label: 'Unit Price',
                        value: _formatCurrency(product.unitPrice),
                      ),
                      _InfoTile(
                        label: 'Tax Rate',
                        value: '%${product.taxRate}',
                      ),
                      _InfoTile(
                        label: 'Price',
                        value: _formatCurrency(product.price),
                        emphasize: true,
                      ),
                      _InfoTile(
                        label: 'Stock',
                        value: _formatStock(product.stockInfo),
                        muted: product.stockInfo == null,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton.icon(
                      key: ValueKey('edit_${product.barcodeNo}'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.charcoalInk,
                        side: const BorderSide(color: AppTheme.warmBorder),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        visualDensity: VisualDensity.compact,
                      ),
                      onPressed: () => onEdit(product),
                      icon: const Icon(Icons.edit_outlined, size: 17),
                      label: const Text('Edit'),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      key: ValueKey('delete_${product.barcodeNo}'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.dangerRed,
                        backgroundColor: AppTheme.crimsonSoftTint,
                        side: const BorderSide(
                          color: AppTheme.crimsonSoftBorder,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        visualDensity: VisualDensity.compact,
                      ),
                      onPressed: () => onDelete(product),
                      icon: const Icon(Icons.delete_outline, size: 17),
                      label: const Text('Delete'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _InfoTile extends StatelessWidget {
  final String label;
  final String value;
  final bool emphasize;
  final bool muted;

  const _InfoTile({
    required this.label,
    required this.value,
    this.emphasize = false,
    this.muted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11.5,
            color: AppTheme.mutedInk,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: emphasize ? FontWeight.w800 : FontWeight.w600,
            fontStyle: muted ? FontStyle.italic : FontStyle.normal,
            color: emphasize
                ? AppTheme.crimsonPrimary
                : (muted ? AppTheme.mutedInk : AppTheme.charcoalInk),
          ),
        ),
      ],
    );
  }
}
