import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'database/database_factory_config.dart';
import 'providers/product_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  ensureDatabaseFactoryConfigured();
  runApp(const StoreProductApp());
}

class StoreProductApp extends StatelessWidget {
  final ProductProvider? productProvider;

  const StoreProductApp({
    super.key,
    this.productProvider,
  });

  @override
  Widget build(BuildContext context) {
    final app = MaterialApp(
      title: 'Store Barcode Query',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueGrey),
        useMaterial3: true,
      ),
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Store Product & Barcode Query'),
          backgroundColor: Colors.blueGrey,
          foregroundColor: Colors.white,
        ),
        body: Consumer<ProductProvider>(
          builder: (context, provider, _) {
            return Center(
              child: Card(
                margin: const EdgeInsets.all(24),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.qr_code_scanner,
                        size: 48,
                        color: Colors.blueGrey,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Store Barcode Application Initialized',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        provider.isLoading
                            ? 'Veritabanı yükleniyor...'
                            : 'ProductProvider aktif — Kayıtlı ürün sayısı: ${provider.products.length}',
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );

    if (productProvider != null) {
      return ChangeNotifierProvider<ProductProvider>.value(
        value: productProvider!,
        child: app,
      );
    }

    return ChangeNotifierProvider<ProductProvider>(
      create: (_) => ProductProvider()..loadProducts(),
      child: app,
    );
  }
}
