import 'package:sqflite/sqflite.dart';

import '../models/product.dart';
import 'database_helper.dart';

class DuplicateBarcodeException implements Exception {
  final String barcodeNo;

  const DuplicateBarcodeException(this.barcodeNo);

  @override
  String toString() =>
      'A product with barcode "$barcodeNo" already exists.';
}

class ProductDao {
  final DatabaseHelper _dbHelper;
  final Database? _overrideDatabase;

  ProductDao({
    DatabaseHelper? dbHelper,
    Database? database,
  })  : _dbHelper = dbHelper ?? DatabaseHelper.instance,
        _overrideDatabase = database;

  Future<Database> get _db async =>
      _overrideDatabase ?? await _dbHelper.database;

  /// Retrieves all products ordered alphabetically by ProductName.
  Future<List<Product>> getAllProducts() async {
    final db = await _db;
    final rows = await db.query(
      DatabaseHelper.tableName,
      orderBy: 'ProductName COLLATE NOCASE ASC, BarcodeNo ASC',
    );
    return rows.map(Product.fromMap).toList();
  }

  /// Queries a single product by its primary key [barcodeNo].
  /// Returns `null` if no product matches.
  Future<Product?> getProductByBarcode(String barcodeNo) async {
    final trimmed = barcodeNo.trim();
    if (trimmed.isEmpty) return null;

    final db = await _db;
    final rows = await db.query(
      DatabaseHelper.tableName,
      where: 'BarcodeNo = ?',
      whereArgs: [trimmed],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Product.fromMap(rows.first);
  }

  /// Checks whether a product with [barcodeNo] already exists in `ProductTable`.
  Future<bool> barcodeExists(String barcodeNo) async {
    final existing = await getProductByBarcode(barcodeNo);
    return existing != null;
  }

  /// Inserts a new [product] into `ProductTable`.
  /// Throws [DuplicateBarcodeException] if `BarcodeNo` already exists.
  Future<void> insertProduct(Product product) async {
    final normalizedBarcode = product.barcodeNo.trim();
    if (await barcodeExists(normalizedBarcode)) {
      throw DuplicateBarcodeException(normalizedBarcode);
    }

    final db = await _db;
    try {
      await db.insert(
        DatabaseHelper.tableName,
        product.toMap(),
        conflictAlgorithm: ConflictAlgorithm.abort,
      );
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        throw DuplicateBarcodeException(normalizedBarcode);
      }
      rethrow;
    }
  }

  /// Updates an existing [product] identified by its `BarcodeNo`.
  /// Returns the number of affected rows (1 if updated, 0 if not found).
  Future<int> updateProduct(Product product) async {
    final db = await _db;
    return db.update(
      DatabaseHelper.tableName,
      product.toMap(),
      where: 'BarcodeNo = ?',
      whereArgs: [product.barcodeNo.trim()],
    );
  }

  /// Deletes the product matching [barcodeNo] from `ProductTable`.
  /// Returns the number of deleted rows.
  Future<int> deleteProduct(String barcodeNo) async {
    final db = await _db;
    return db.delete(
      DatabaseHelper.tableName,
      where: 'BarcodeNo = ?',
      whereArgs: [barcodeNo.trim()],
    );
  }
}
