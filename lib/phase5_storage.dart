import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

class Phase5Storage {
  Future<Database>? _database;

  Future<Database> _open() => _database ??= _create();

  Future<Database> _create() async {
    try {
      return await openDatabase(
        join(await getDatabasesPath(), 'phase5_goals.db'),
        version: 1,
        onCreate: (db, version) => db.execute(
          'CREATE TABLE goal_state (id INTEGER PRIMARY KEY, data TEXT NOT NULL)',
        ),
      );
    } catch (_) {
      _database = null;
      rethrow;
    }
  }

  Future<String?> read() async {
    final db = await _open();
    final rows = await db.query('goal_state', where: 'id = ?', whereArgs: [1]);
    if (rows.isNotEmpty) return rows.first['data'] as String;
    // Preserve goals saved by the earlier SharedPreferences version.
    final old = await SharedPreferencesAsync().getString('study_planner_goals');
    if (old != null) await write(old);
    return old;
  }

  Future<void> write(String data) async {
    final db = await _open();
    await db.insert('goal_state', {
      'id': 1,
      'data': data,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }
}
