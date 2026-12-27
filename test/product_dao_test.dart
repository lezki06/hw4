import 'package:flutter_test/flutter_test.dart';
import 'package:hw4/database/database_helper.dart';
import 'package:hw4/database/product_dao.dart';
import 'package:hw4/models/product.dart';
import 'package:sqflite/sqflite.dart';

void main() {
  late Database db;
  late ProductDao dao;

  setUp(() async {
    db = await DatabaseHelper.openInMemoryDatabase();
    dao = ProductDao(database: db);
  });

  tearDown(() async {
    await db.close();
  });

  group('Product Model & SQLite ProductDao Tests', () {
    test('calculates price accurately from unitPrice and taxRate', () {
      expect(Product.calculatePrice(100.0, 20), 120.0);
      expect(Product.calculatePrice(49.90, 10), 54.89);
    });

    test('inserts and queries product with non-null StockInfo', () async {
      final product = Product(
        barcodeNo: '8690001000011',
        productName: 'Tam Yağlı Süt 1L',
        category: 'Süt Ürünleri',
        unitPrice: 30.0,
        taxRate: 10,
        price: Product.calculatePrice(30.0, 10),
        stockInfo: 45,
      );

      await dao.insertProduct(product);

      final fetched = await dao.getProductByBarcode('8690001000011');
      expect(fetched, isNotNull);
      expect(fetched, equals(product));

      final all = await dao.getAllProducts();
      expect(all.length, 1);
      expect(all.first.stockInfo, 45);
    });

    test('allows StockInfo to be null (optional stock attribute)', () async {
      const productWithoutStock = Product(
        barcodeNo: '8690002000022',
        productName: 'Filtre Kahve 250g',
        category: 'İçecek',
        unitPrice: 150.0,
        taxRate: 10,
        price: 165.0,
        stockInfo: null,
      );

      await dao.insertProduct(productWithoutStock);

      final fetched = await dao.getProductByBarcode('8690002000022');
      expect(fetched, isNotNull);
      expect(fetched!.stockInfo, isNull);
      expect(fetched.productName, 'Filtre Kahve 250g');
    });

    test('prevents duplicate BarcodeNo insertion', () async {
      const first = Product(
        barcodeNo: '8690003000033',
        productName: 'Çikolata 80g',
        category: 'Atıştırmalık',
        unitPrice: 25.0,
        taxRate: 10,
        price: 27.5,
        stockInfo: 10,
      );
      const duplicate = Product(
        barcodeNo: '8690003000033',
        productName: 'Başka Ürün',
        category: 'Diğer',
        unitPrice: 50.0,
        taxRate: 20,
        price: 60.0,
        stockInfo: 5,
      );

      await dao.insertProduct(first);

      await expectLater(
        dao.insertProduct(duplicate),
        throwsA(isA<DuplicateBarcodeException>()),
      );
    });

    test('updates existing product values including clearing StockInfo', () async {
      const initial = Product(
        barcodeNo: '8690004000044',
        productName: 'Zeytinyağı 1L',
        category: 'Temel Gıda',
        unitPrice: 300.0,
        taxRate: 1,
        price: 303.0,
        stockInfo: 20,
      );

      await dao.insertProduct(initial);

      final updated = initial.copyWith(
        unitPrice: 320.0,
        price: Product.calculatePrice(320.0, 1),
        clearStockInfo: true,
      );

      final rowsAffected = await dao.updateProduct(updated);
      expect(rowsAffected, 1);

      final fetched = await dao.getProductByBarcode('8690004000044');
      expect(fetched, equals(updated));
      expect(fetched!.stockInfo, isNull);
    });

    test('deletes product by BarcodeNo and returns null for missing barcode', () async {
      const product = Product(
        barcodeNo: '8690005000055',
        productName: 'Makarna 500g',
        category: 'Temel Gıda',
        unitPrice: 20.0,
        taxRate: 1,
        price: 20.2,
        stockInfo: 100,
      );

      await dao.insertProduct(product);
      expect(await dao.barcodeExists('8690005000055'), isTrue);

      final deletedCount = await dao.deleteProduct('8690005000055');
      expect(deletedCount, 1);
      expect(await dao.getProductByBarcode('8690005000055'), isNull);
    });
  });
}
