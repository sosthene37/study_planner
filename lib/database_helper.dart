import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

abstract interface class GoalStore {
  Future<int> insertGoal(Map<String, Object?> goal);

  Future<List<Map<String, Object?>>> getGoals();

  Future<void> updateGoal(int id, bool done);

  Future<void> deleteGoal(int id);
}

class DatabaseHelper implements GoalStore {
  DatabaseHelper._([this._databasePath]);

  // Use an isolated database file for integration tests.
  DatabaseHelper.forTesting(String databasePath) : this._(databasePath);

  final String? _databasePath;

  static final DatabaseHelper instance = DatabaseHelper._();

  Database? _database;

  Future<void> initDatabase() async {
    await _getDatabase();
  }

  Future<Database> _getDatabase() async {
    if (_database != null) return _database!;

    final databasesPath = await getDatabasesPath();
    final databasePath = _databasePath ?? join(databasesPath, 'goals.db');
    _database = await openDatabase(
      databasePath,
      version: 1,
      onCreate: (database, version) async {
        await database.execute('''
          CREATE TABLE goals (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            subject TEXT NOT NULL,
            hours INTEGER NOT NULL,
            done INTEGER NOT NULL DEFAULT 0
          )
        ''');

        final batch = database.batch();
        batch.insert('goals', {
          'subject': 'Mathematics',
          'hours': 4,
          'done': 0,
        });
        batch.insert('goals', {'subject': 'Physics', 'hours': 3, 'done': 0});
        batch.insert('goals', {'subject': 'English', 'hours': 2, 'done': 1});
        await batch.commit(noResult: true);
      },
    );

    return _database!;
  }

  Future<void> close() async {
    final database = _database;
    _database = null;
    if (database != null) await database.close();
  }

  @override
  Future<int> insertGoal(Map<String, Object?> goal) async {
    final database = await _getDatabase();
    return database.insert('goals', {
      'subject': goal['subject'],
      'hours': goal['hours'],
      'done': goal['done'] == true ? 1 : 0,
    });
  }

  @override
  Future<List<Map<String, Object?>>> getGoals() async {
    final database = await _getDatabase();
    final rows = await database.query('goals', orderBy: 'id ASC');

    return rows.map((row) {
      return {...row, 'done': row['done'] == 1};
    }).toList();
  }

  @override
  Future<void> updateGoal(int id, bool done) async {
    final database = await _getDatabase();
    await database.update(
      'goals',
      {'done': done ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<void> deleteGoal(int id) async {
    final database = await _getDatabase();
    await database.delete('goals', where: 'id = ?', whereArgs: [id]);
  }
}
