import 'dart:io';

import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void configurePlatformDatabaseFactory() {
  if (Platform.isWindows || Platform.isLinux) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
}

DatabaseFactory get testDatabaseFactory {
  sqfliteFfiInit();
  return databaseFactoryFfiNoIsolate;
}
