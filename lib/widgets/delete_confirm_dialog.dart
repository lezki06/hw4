import 'package:flutter/material.dart';

import '../models/product.dart';

class DeleteConfirmDialog extends StatelessWidget {
  final Product product;

  const DeleteConfirmDialog({
    super.key,
    required this.product,
  });

  static Future<bool> show(BuildContext context, Product product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => DeleteConfirmDialog(product: product),
    );
    return confirmed ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AlertDialog(
      icon: Icon(
        Icons.warning_amber_rounded,
        color: colorScheme.error,
        size: 36,
      ),
      title: const Text('Delete Product'),
      content: Text(
        'Are you sure you want to delete "${product.productName}" '
        '(Barcode: ${product.barcodeNo})?',
      ),
      actions: [
        TextButton(
          key: const ValueKey('delete_cancel_button'),
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton.icon(
          key: const ValueKey('delete_confirm_button'),
          style: FilledButton.styleFrom(
            backgroundColor: colorScheme.error,
            foregroundColor: colorScheme.onError,
          ),
          onPressed: () => Navigator.of(context).pop(true),
          icon: const Icon(Icons.delete_outline, size: 18),
          label: const Text('Delete'),
        ),
      ],
    );
  }
}
