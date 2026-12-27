import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hw4/database/database_helper.dart';
import 'package:hw4/database/product_dao.dart';
import 'package:hw4/main.dart';
import 'package:hw4/models/product.dart';
import 'package:hw4/providers/product_provider.dart';

void main() {
  testWidgets(
    'MainScreen displays products, highlights existing barcode, and prompts dialog when barcode not found',
    (WidgetTester tester) async {
      final db = await DatabaseHelper.openInMemoryDatabase();
      final provider = ProductProvider(dao: ProductDao(database: db));
      await provider.addProduct(
        const Product(
          barcodeNo: '8690001001',
          productName: 'Organic Whole Milk 1L',
          category: 'Dairy',
          unitPrice: 35.0,
          taxRate: 10,
          price: 38.5,
          stockInfo: 42,
        ),
      );
      provider.clearSearch();

      addTearDown(() async {
        await db.close();
      });

      await tester.pumpWidget(StoreProductApp(productProvider: provider));
      await tester.pumpAndSettle();

      // Verify top search bar and product row exist
      expect(find.byKey(const ValueKey('barcode_search_field')), findsOneWidget);
      expect(find.byKey(const ValueKey('barcode_search_button')), findsOneWidget);
      expect(find.text('Organic Whole Milk 1L'), findsOneWidget);

      // 1) Search existing barcode via Search button -> highlights match
      await tester.enterText(
        find.byKey(const ValueKey('barcode_search_field')),
        '8690001001',
      );
      await tester.tap(find.byKey(const ValueKey('barcode_search_button')));
      await tester.pumpAndSettle();

      expect(provider.highlightedBarcode, '8690001001');
      expect(
        find.textContaining('Highlighted match: Organic Whole Milk 1L'),
        findsOneWidget,
      );

      // 2) Search non-existent barcode via Search button -> opens exact required dialog
      await tester.enterText(
        find.byKey(const ValueKey('barcode_search_field')),
        '9999999999',
      );
      await tester.tap(find.byKey(const ValueKey('barcode_search_button')));
      await tester.pumpAndSettle();

      expect(
        find.text('Product not found. Would you like to add a new product?'),
        findsOneWidget,
      );
    },
  );
}
