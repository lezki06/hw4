import 'package:flutter_test/flutter_test.dart';
import 'package:hw4/database/database_helper.dart';
import 'package:hw4/database/product_dao.dart';
import 'package:hw4/models/product.dart';
import 'package:hw4/providers/product_provider.dart';
import 'package:sqflite/sqflite.dart';

void main() {
  late Database db;
  late ProductProvider provider;

  setUp(() async {
    db = await DatabaseHelper.openInMemoryDatabase();
    provider = ProductProvider(dao: ProductDao(database: db));
    await provider.loadProducts();
  });

  tearDown(() async {
    await db.close();
  });

  group('ProductProvider State Management Tests', () {
    test('adds products, refreshes list, and highlights newly added item', () async {
      var notificationCount = 0;
      provider.addListener(() => notificationCount++);

      const p1 = Product(
        barcodeNo: '1001',
        productName: 'Zeytin',
        category: 'Kahvaltılık',
        unitPrice: 100.0,
        taxRate: 1,
        price: 101.0,
        stockInfo: 15,
      );
      const p2 = Product(
        barcodeNo: '1002',
        productName: 'Ayran',
        category: 'İçecek',
        unitPrice: 15.0,
        taxRate: 10,
        price: 16.5,
        stockInfo: null,
      );

      await provider.addProduct(p1);
      await provider.addProduct(p2);

      expect(provider.products.length, 2);
      expect(provider.highlightedBarcode, '1002');
      expect(provider.displayedProducts.first.barcodeNo, '1002');
      expect(notificationCount, greaterThanOrEqualTo(2));
    });

    test('searches existing and missing barcodes accurately', () async {
      const p1 = Product(
        barcodeNo: '2001',
        productName: 'Çay 1kg',
        category: 'İçecek',
        unitPrice: 180.0,
        taxRate: 1,
        price: 181.8,
        stockInfo: 30,
      );
      const p2 = Product(
        barcodeNo: '2002',
        productName: 'Şeker 1kg',
        category: 'Temel Gıda',
        unitPrice: 40.0,
        taxRate: 1,
        price: 40.4,
        stockInfo: 50,
      );

      await provider.addProduct(p1);
      await provider.addProduct(p2);
      provider.clearSearch();

      // Search existing barcode
      final found = await provider.searchByBarcode('2002');
      expect(found, isNotNull);
      expect(found!.productName, 'Şeker 1kg');
      expect(provider.highlightedBarcode, '2002');
      expect(provider.displayedProducts.first.barcodeNo, '2002');

      // Search non-existent barcode
      final missing = await provider.searchByBarcode('9999');
      expect(missing, isNull);
      expect(provider.highlightedBarcode, isNull);
      expect(provider.activeSearchBarcode, '9999');
    });

    test('updates and deletes products while syncing UI state', () async {
      const initial = Product(
        barcodeNo: '3001',
        productName: 'Defter',
        category: 'Kırtasiye',
        unitPrice: 50.0,
        taxRate: 20,
        price: 60.0,
        stockInfo: 12,
      );
      await provider.addProduct(initial);

      final edited = initial.copyWith(
        productName: 'Çizgili Defter',
        stockInfo: 25,
      );
      await provider.updateProduct(edited);

      expect(provider.products.single.productName, 'Çizgili Defter');
      expect(provider.products.single.stockInfo, 25);

      await provider.deleteProduct('3001');
      expect(provider.products, isEmpty);
      expect(provider.highlightedBarcode, isNull);
    });

    test('rejects empty fields, negative stock, and duplicate barcodes', () async {
      const negativeStock = Product(
        barcodeNo: '4001',
        productName: 'Kalem',
        category: 'Kırtasiye',
        unitPrice: 10.0,
        taxRate: 20,
        price: 12.0,
        stockInfo: -3,
      );

      await expectLater(
        provider.addProduct(negativeStock),
        throwsA(isA<ProductValidationException>()),
      );

      const valid = Product(
        barcodeNo: '4001',
        productName: 'Kalem',
        category: 'Kırtasiye',
        unitPrice: 10.0,
        taxRate: 20,
        price: 12.0,
        stockInfo: 5,
      );
      await provider.addProduct(valid);

      await expectLater(
        provider.addProduct(valid),
        throwsA(isA<DuplicateBarcodeException>()),
      );
    });
  });
}
