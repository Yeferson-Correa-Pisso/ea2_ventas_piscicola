import 'dart:io';

import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:ea2_ventas_piscicola/database/database_helper.dart';

Future<Directory> configureTestDatabase(String suiteName) async {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfiNoIsolate;

  final directory = await Directory.systemTemp.createTemp(
    'ea2_ventas_$suiteName-',
  );
  await databaseFactory.setDatabasesPath(directory.path);

  return directory;
}

Future<void> closeTestDatabase(Directory directory) async {
  final database = await DatabaseHelper.instance.database;
  await database.close();
  await directory.delete(recursive: true);
}
