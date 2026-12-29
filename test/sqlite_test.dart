import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../test_support/sqlite_checks.dart';

void main() {
  test('SQLite persists changes across database reopen', () async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    final directory = await Directory.systemTemp.createTemp(
      'study_planner_test_',
    );
    final path = p.join(directory.path, 'goals.db');
    try {
      await checkSqlitePersistence(path);
    } finally {
      await deleteDatabase(path);
      await directory.delete(recursive: true);
    }
  });
}
