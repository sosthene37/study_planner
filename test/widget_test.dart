import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_planner/database_helper.dart';
import 'package:study_planner/main.dart';

void main() {
  testWidgets('goal updates refresh the list and summary', (tester) async {
    final storage = _MemoryGoalStore();
    await tester.pumpWidget(StudyPlannerApp(storage: storage));
    await tester.pumpAndSettle();

    expect(find.text('Mathematics'), findsOneWidget);
    expect(_summaryValue(tester, 'total-hours-value'), 9);
    expect(_summaryValue(tester, 'completed-goals-value'), 1);
    expect(_summaryValue(tester, 'remaining-goals-value'), 2);

    await tester.tap(find.byKey(const ValueKey('toggle-goal-1')));
    await tester.pumpAndSettle();

    expect(_summaryValue(tester, 'completed-goals-value'), 2);
    expect(_summaryValue(tester, 'remaining-goals-value'), 1);

    await tester.tap(find.byTooltip('Delete Physics'));
    await tester.pumpAndSettle();

    expect(find.text('Physics'), findsNothing);
    expect(_summaryValue(tester, 'total-hours-value'), 6);
    expect(_summaryValue(tester, 'remaining-goals-value'), 0);

    await tester.tap(find.byTooltip('Delete Mathematics'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Delete English'));
    await tester.pumpAndSettle();
    expect(
      find.text('No study goals yet. Tap + to add your first one!'),
      findsOneWidget,
    );
    expect(_summaryValue(tester, 'total-hours-value'), 0);
  });

  testWidgets('add-goal screen validates input and returns a saved goal', (
    tester,
  ) async {
    final storage = _MemoryGoalStore();
    await tester.pumpWidget(StudyPlannerApp(storage: storage));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('add-goal-button')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('save-goal-button')));
    await tester.pump();
    expect(find.text('Enter a subject.'), findsOneWidget);
    expect(
      find.text('Enter a whole number greater than zero.'),
      findsOneWidget,
    );

    await tester.enterText(
      find.byKey(const ValueKey('subject-input')),
      'Biology',
    );
    await tester.enterText(find.byKey(const ValueKey('hours-input')), '5');
    await tester.tap(find.byKey(const ValueKey('save-goal-button')));
    await tester.pumpAndSettle();

    expect(find.text('Biology'), findsOneWidget);
    expect(_summaryValue(tester, 'total-hours-value'), 14);
    expect(storage.goals, hasLength(4));
  });
}

int _summaryValue(WidgetTester tester, String key) {
  final value = tester.widget<Text>(find.byKey(ValueKey(key))).data!;
  return int.parse(value);
}

class _MemoryGoalStore implements GoalStore {
  final List<Map<String, Object?>> goals = [
    {'id': 1, 'subject': 'Mathematics', 'hours': 4, 'done': false},
    {'id': 2, 'subject': 'Physics', 'hours': 3, 'done': false},
    {'id': 3, 'subject': 'English', 'hours': 2, 'done': true},
  ];

  int _nextId = 4;

  @override
  Future<int> insertGoal(Map<String, Object?> goal) async {
    final id = _nextId++;
    goals.add({...goal, 'id': id});
    return id;
  }

  @override
  Future<List<Map<String, Object?>>> getGoals() async {
    return goals.map((goal) => Map<String, Object?>.from(goal)).toList();
  }

  @override
  Future<void> updateGoal(int id, bool done) async {
    final goal = goals.firstWhere((item) => item['id'] == id);
    goal['done'] = done;
  }

  @override
  Future<void> deleteGoal(int id) async {
    goals.removeWhere((goal) => goal['id'] == id);
  }
}
