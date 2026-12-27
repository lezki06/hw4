import 'package:flutter/material.dart';

import 'database/database_factory_config.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  ensureDatabaseFactoryConfigured();
  runApp(const StoreProductApp());
}

class StoreProductApp extends StatelessWidget {
  const StoreProductApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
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
        body: const Center(
          child: Card(
            margin: EdgeInsets.all(24),
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.qr_code_scanner, size: 48, color: Colors.blueGrey),
                  SizedBox(height: 12),
                  Text(
                    'Store Barcode Application Initialized',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'SQLite ProductTable ve DAO katmanı hazır.',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
