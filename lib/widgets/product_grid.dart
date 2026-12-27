import 'package:flutter/material.dart';

import '../models/product.dart';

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
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      elevation: 1,
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: maxWidth - 8),
            child: DataTable(
              showCheckboxColumn: false,
              columnSpacing: 20,
              horizontalMargin: 16,
              headingRowColor: WidgetStatePropertyAll(
                colorScheme.surfaceContainerHighest,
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
                      return colorScheme.primaryContainer.withValues(
                        alpha: 0.55,
                      );
                    }
                    return null;
                  }),
                  cells: [
                    DataCell(
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isHighlighted) ...[
                            Icon(
                              Icons.label_important,
                              size: 18,
                              color: colorScheme.primary,
                            ),
                            const SizedBox(width: 6),
                          ],
                          SelectableText(
                            product.barcodeNo,
                            style: TextStyle(
                              fontWeight: isHighlighted
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    ),
                    DataCell(
                      Text(
                        product.productName,
                        style: TextStyle(
                          fontWeight: isHighlighted
                              ? FontWeight.bold
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                    DataCell(Text(product.category)),
                    DataCell(Text(_formatCurrency(product.unitPrice))),
                    DataCell(Text('%${product.taxRate}')),
                    DataCell(
                      Text(
                        _formatCurrency(product.price),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    DataCell(
                      Text(
                        _formatStock(product.stockInfo),
                        style: TextStyle(
                          fontStyle: product.stockInfo == null
                              ? FontStyle.italic
                              : FontStyle.normal,
                          color: product.stockInfo == null
                              ? colorScheme.outline
                              : null,
                        ),
                      ),
                    ),
                    DataCell(
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            key: ValueKey('edit_${product.barcodeNo}'),
                            tooltip: 'Edit Product',
                            icon: const Icon(Icons.edit_outlined),
                            onPressed: () => onEdit(product),
                          ),
                          IconButton(
                            key: ValueKey('delete_${product.barcodeNo}'),
                            tooltip: 'Delete Product',
                            icon: Icon(
                              Icons.delete_outline,
                              color: colorScheme.error,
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

  Widget _buildMobileCardList(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ListView.separated(
      itemCount: products.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final product = products[index];
        final isHighlighted =
            highlightedBarcode != null &&
            product.barcodeNo == highlightedBarcode;

        return Card(
          key: ValueKey('card_${product.barcodeNo}'),
          elevation: isHighlighted ? 3 : 1,
          color: isHighlighted
              ? colorScheme.primaryContainer.withValues(alpha: 0.45)
              : null,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: isHighlighted
                ? BorderSide(color: colorScheme.primary, width: 2)
                : BorderSide(color: colorScheme.outlineVariant),
          ),
          child: Padding(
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
                            product.productName,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Chip(
                                label: Text('Barcode: ${product.barcodeNo}'),
                                visualDensity: VisualDensity.compact,
                              ),
                              Chip(
                                label: Text(product.category),
                                visualDensity: VisualDensity.compact,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (isHighlighted)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.primary,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'MATCH',
                          style: TextStyle(
                            color: colorScheme.onPrimary,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
                const Divider(height: 18),
                Wrap(
                  spacing: 18,
                  runSpacing: 8,
                  children: [
                    _InfoTile(
                      label: 'Unit Price',
                      value: _formatCurrency(product.unitPrice),
                    ),
                    _InfoTile(label: 'Tax Rate', value: '%${product.taxRate}'),
                    _InfoTile(
                      label: 'Price',
                      value: _formatCurrency(product.price),
                      emphasize: true,
                    ),
                    _InfoTile(
                      label: 'Stock',
                      value: _formatStock(product.stockInfo),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton.icon(
                      key: ValueKey('edit_${product.barcodeNo}'),
                      onPressed: () => onEdit(product),
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      label: const Text('Edit'),
                    ),
                    const SizedBox(width: 8),
                    TextButton.icon(
                      key: ValueKey('delete_${product.barcodeNo}'),
                      onPressed: () => onDelete(product),
                      icon: Icon(
                        Icons.delete_outline,
                        size: 18,
                        color: colorScheme.error,
                      ),
                      label: Text(
                        'Delete',
                        style: TextStyle(color: colorScheme.error),
                      ),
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

  const _InfoTile({
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: emphasize ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
