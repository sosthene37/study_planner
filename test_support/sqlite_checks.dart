import 'package:flutter_test/flutter_test.dart';
import 'package:study_planner/database_helper.dart';

Future<void> checkSqlitePersistence(String path) async {
  final store = DatabaseHelper.forTesting(path);
  try {
    await store.initDatabase();
    final initial = await store.getGoals();
    expect(initial, hasLength(3));
    final id = await store.insertGoal({
      'subject': 'Biology',
      'hours': 5,
      'done': false,
    });
    await store.updateGoal(id, true);
    await store.close();

    final reopened = await store.getGoals();
    final goal = reopened.singleWhere((item) => item['id'] == id);
    expect(goal['subject'], 'Biology');
    expect(goal['hours'], 5);
    expect(goal['done'], isTrue);

    await store.deleteGoal(id);
    await store.close();
    final afterDelete = await store.getGoals();
    expect(afterDelete.where((item) => item['id'] == id), isEmpty);
    expect(afterDelete, hasLength(3));
  } finally {
    await store.close();
  }
}
