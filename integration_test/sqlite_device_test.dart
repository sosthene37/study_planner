import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../test_support/sqlite_checks.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('SQLite persists changes on the device', (tester) async {
    final path = p.join(
      await getDatabasesPath(),
      'study_planner_test_${DateTime.now().microsecondsSinceEpoch}.db',
    );
    try {
      await checkSqlitePersistence(path);
    } finally {
      await deleteDatabase(path);
    }
  });
}
