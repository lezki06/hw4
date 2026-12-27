import 'package:flutter_test/flutter_test.dart';
import 'package:hw4/database/database_helper.dart';
import 'package:hw4/database/product_dao.dart';
import 'package:hw4/main.dart';
import 'package:hw4/providers/product_provider.dart';

void main() {
  testWidgets('App initializes with ProductProvider smoke test', (
    WidgetTester tester,
  ) async {
    late ProductProvider provider;
    final db = await tester.runAsync(() async {
      final database = await DatabaseHelper.openInMemoryDatabase();
      provider = ProductProvider(dao: ProductDao(database: database));
      await provider.loadProducts();
      return database;
    });

    addTearDown(() async {
      await db?.close();
    });

    await tester.pumpWidget(StoreProductApp(productProvider: provider));
    await tester.pump();

    expect(find.text('Store Product & Barcode Query'), findsOneWidget);
    expect(find.text('Store Barcode Application Initialized'), findsOneWidget);
    expect(
      find.text('ProductProvider aktif — Kayıtlı ürün sayısı: 0'),
      findsOneWidget,
    );
  });
}
