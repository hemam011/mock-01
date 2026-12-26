import 'dart:async';

import 'package:calm_campus/data/app_database.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  AppDatabase.useInMemoryForTests = true;
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
  await testMain();
}
