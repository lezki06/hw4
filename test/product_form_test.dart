import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hw4/database/database_helper.dart';
import 'package:hw4/database/product_dao.dart';
import 'package:hw4/main.dart';
import 'package:hw4/providers/product_provider.dart';

void main() {
  testWidgets(
    'Add Product flow from Not Found dialog pre-fills barcode, auto-calculates price, allows null stock, and validates duplicates/negatives',
    (WidgetTester tester) async {
      final db = await DatabaseHelper.openInMemoryDatabase();
      final provider = ProductProvider(dao: ProductDao(database: db));
      await provider.loadProducts();

      addTearDown(() async {
        await db.close();
      });

      await tester.pumpWidget(StoreProductApp(productProvider: provider));
      await tester.pumpAndSettle();

      // 1) Search missing barcode -> tap "Add Product" in Not Found dialog
      await tester.enterText(
        find.byKey(const ValueKey('barcode_search_field')),
        '86912345',
      );
      await tester.tap(find.byKey(const ValueKey('barcode_search_button')));
      await tester.pumpAndSettle();

      expect(
        find.text('Product not found. Would you like to add a new product?'),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('not_found_add_button')));
      await tester.pumpAndSettle();

      // Form should be open with barcode pre-filled
      final barcodeFormField = tester.widget<TextFormField>(
        find.byKey(const ValueKey('form_barcode_field')),
      );
      expect(barcodeFormField.controller?.text, '86912345');

      // 2) Test empty field validation
      await tester.tap(find.byKey(const ValueKey('form_save_button')));
      await tester.pumpAndSettle();
      expect(find.text('Product name is required.'), findsOneWidget);
      expect(find.text('Category is required.'), findsOneWidget);

      // 3) Test negative stock validation
      await tester.enterText(
        find.byKey(const ValueKey('form_name_field')),
        'Mineral Water 6x',
      );
      await tester.enterText(
        find.byKey(const ValueKey('form_category_field')),
        'Beverages',
      );
      await tester.enterText(
        find.byKey(const ValueKey('form_unit_price_field')),
        '50',
      );
      await tester.enterText(
        find.byKey(const ValueKey('form_tax_rate_field')),
        '10',
      );
      await tester.pump();

      // Verify Price auto-calculated to 55.00
      final priceFormField = tester.widget<TextFormField>(
        find.byKey(const ValueKey('form_price_field')),
      );
      expect(priceFormField.controller?.text, '55.00');

      final stockFieldFinder = find.byKey(const ValueKey('form_stock_field'));
      await tester.ensureVisible(stockFieldFinder);
      await tester.enterText(stockFieldFinder, '-5');
      await tester.tap(find.byKey(const ValueKey('form_save_button')));
      await tester.pumpAndSettle();
      expect(find.text('Stock cannot be negative.'), findsOneWidget);

      // 4) Clear stock (nullable StockInfo) and save successfully
      await tester.ensureVisible(stockFieldFinder);
      await tester.enterText(stockFieldFinder, '');
      await tester.tap(find.byKey(const ValueKey('form_save_button')));
      await tester.pumpAndSettle();

      expect(provider.products.length, 1);
      expect(provider.products.single.productName, 'Mineral Water 6x');
      expect(provider.products.single.price, 55.0);
      expect(provider.products.single.stockInfo, isNull);
      expect(find.text('Mineral Water 6x'), findsOneWidget);

      // 5) Prevent duplicate barcode when adding again
      await tester.tap(find.byKey(const ValueKey('appbar_add_product_button')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('form_barcode_field')),
        '86912345',
      );
      await tester.enterText(
        find.byKey(const ValueKey('form_name_field')),
        'Duplicate Item',
      );
      await tester.enterText(
        find.byKey(const ValueKey('form_category_field')),
        'Other',
      );
      await tester.enterText(
        find.byKey(const ValueKey('form_unit_price_field')),
        '10',
      );
      await tester.tap(find.byKey(const ValueKey('form_save_button')));
      await tester.pumpAndSettle();

      expect(
        find.text('A product with barcode "86912345" already exists.'),
        findsOneWidget,
      );

      // Cancel duplicate dialog
      await tester.tap(find.byKey(const ValueKey('form_cancel_button')));
      await tester.pumpAndSettle();

      // 6) Edit existing product using the same form
      await tester.tap(find.byKey(const ValueKey('edit_86912345')));
      await tester.pumpAndSettle();

      expect(find.text('Edit Product'), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('form_name_field')),
        'Sparkling Mineral Water 6x',
      );
      await tester.enterText(
        find.byKey(const ValueKey('form_stock_field')),
        '24',
      );
      await tester.tap(find.byKey(const ValueKey('form_save_button')));
      await tester.pumpAndSettle();

      expect(provider.products.single.productName, 'Sparkling Mineral Water 6x');
      expect(provider.products.single.stockInfo, 24);
      expect(find.text('Sparkling Mineral Water 6x'), findsOneWidget);
    },
  );
}
