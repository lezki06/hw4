import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'database/database_factory_config.dart';
import 'providers/product_provider.dart';
import 'screens/main_screen.dart';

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
      home: const MainScreen(),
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
