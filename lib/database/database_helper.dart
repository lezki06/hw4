import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'database_factory_config.dart';

class DatabaseHelper {
  static const String databaseName = 'store_products.db';
  static const int databaseVersion = 1;
  static const String tableName = 'ProductTable';

  static const String createTableSql = '''
    CREATE TABLE $tableName (
      BarcodeNo TEXT PRIMARY KEY,
      ProductName TEXT NOT NULL,
      Category TEXT NOT NULL,
      UnitPrice REAL NOT NULL CHECK (UnitPrice >= 0),
      TaxRate INTEGER NOT NULL CHECK (TaxRate >= 0),
      Price REAL NOT NULL CHECK (Price >= 0),
      StockInfo INTEGER CHECK (StockInfo IS NULL OR StockInfo >= 0)
    )
  ''';

  DatabaseHelper._internal();

  static final DatabaseHelper instance = DatabaseHelper._internal();

  Database? _database;

  Future<Database> get database async {
    if (_database != null && _database!.isOpen) {
      return _database!;
    }
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    ensureDatabaseFactoryConfigured();

    final String dbPath;
    if (kIsWeb) {
      dbPath = databaseName;
    } else {
      final dirPath = await getDatabasesPath();
      dbPath = join(dirPath, databaseName);
    }

    return openDatabase(
      dbPath,
      version: databaseVersion,
      onCreate: onCreateDatabase,
    );
  }

  static Future<void> onCreateDatabase(Database db, int version) async {
    await db.execute(createTableSql);
  }

  /// Opens an isolated in-memory SQLite database for unit and widget tests.
  static Future<Database> openInMemoryDatabase() async {
    return platformTestDatabaseFactory.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: databaseVersion,
        onCreate: onCreateDatabase,
      ),
    );
  }

  Future<void> close() async {
    if (_database != null && _database!.isOpen) {
      await _database!.close();
    }
    _database = null;
  }
}
