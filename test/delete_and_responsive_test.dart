import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hw4/database/database_helper.dart';
import 'package:hw4/database/product_dao.dart';
import 'package:hw4/main.dart';
import 'package:hw4/models/product.dart';
import 'package:hw4/providers/product_provider.dart';

void main() {
  testWidgets(
    'Delete button shows confirmation dialog, Cancel preserves item, Confirm removes item and refreshes UI',
    (WidgetTester tester) async {
      final db = await DatabaseHelper.openInMemoryDatabase();
      final provider = ProductProvider(dao: ProductDao(database: db));
      await provider.addProduct(
        const Product(
          barcodeNo: '8695550001',
          productName: 'Green Tea 20 Bags',
          category: 'Beverages',
          unitPrice: 60.0,
          taxRate: 10,
          price: 66.0,
          stockInfo: 15,
        ),
      );
      provider.clearSearch();

      addTearDown(() async {
        await db.close();
      });

      await tester.pumpWidget(StoreProductApp(productProvider: provider));
      await tester.pumpAndSettle();

      expect(find.text('Green Tea 20 Bags'), findsOneWidget);

      // 1) Tap Delete -> Cancel keeps product
      await tester.tap(find.byKey(const ValueKey('delete_8695550001')));
      await tester.pumpAndSettle();

      expect(find.text('Delete Product'), findsOneWidget);
      expect(
        find.textContaining('Are you sure you want to delete "Green Tea 20 Bags"'),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('delete_cancel_button')));
      await tester.pumpAndSettle();

      expect(provider.products.length, 1);
      expect(find.text('Green Tea 20 Bags'), findsOneWidget);

      // 2) Tap Delete -> Confirm deletes product from SQLite and refreshes UI
      await tester.tap(find.byKey(const ValueKey('delete_8695550001')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('delete_confirm_button')));
      await tester.pumpAndSettle();

      expect(provider.products, isEmpty);
      expect(find.text('Green Tea 20 Bags'), findsNothing);
      expect(find.text('No products registered yet'), findsOneWidget);
    },
  );

  testWidgets(
    'Responsive layout switches cleanly between narrow mobile Cards and wide desktop DataTable without overflow',
    (WidgetTester tester) async {
      final db = await DatabaseHelper.openInMemoryDatabase();
      final provider = ProductProvider(dao: ProductDao(database: db));
      await provider.addProduct(
        const Product(
          barcodeNo: '8697770001',
          productName: 'Roasted Almonds 150g',
          category: 'Snacks',
          unitPrice: 120.0,
          taxRate: 10,
          price: 132.0,
          stockInfo: null,
        ),
      );
      provider.clearSearch();

      addTearDown(() async {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        await db.close();
      });

      // Narrow phone screen (360 x 780) -> Card layout
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(360, 780);

      await tester.pumpWidget(StoreProductApp(productProvider: provider));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('card_8697770001')), findsOneWidget);
      expect(find.byType(DataTable), findsNothing);
      expect(tester.takeException(), isNull);

      // Wide desktop screen (1280 x 800) -> DataTable layout
      tester.view.physicalSize = const Size(1280, 800);
      await tester.pumpAndSettle();

      expect(find.byType(DataTable), findsOneWidget);
      expect(find.text('Roasted Almonds 150g'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
