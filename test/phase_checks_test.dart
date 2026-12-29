import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_planner/goal_entry_screen.dart';
import 'package:study_planner/phase3.dart' as phase3;

void main() {
  testWidgets('phase three updates statistics when goals change', (
    tester,
  ) async {
    await tester.pumpWidget(const phase3.StudyPlannerApp());
    expect(find.text('Total hours: 9'), findsOneWidget);
    expect(find.text('Completed: 1'), findsOneWidget);
    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();
    expect(find.text('Completed: 2'), findsOneWidget);
    expect(find.text('Remaining: 1'), findsOneWidget);
  });

  testWidgets('goal entry validates subject and hours', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: GoalEntryScreen()));
    await tester.tap(find.text('Save goal'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a subject.'), findsOneWidget);
    expect(
      find.text('Enter a whole number greater than zero.'),
      findsOneWidget,
    );
    await tester.enterText(find.byType(TextFormField).first, 'Biology');
    await tester.enterText(find.byType(TextFormField).last, '0');
    await tester.tap(find.text('Save goal'));
    await tester.pumpAndSettle();
    expect(
      find.text('Enter a whole number greater than zero.'),
      findsOneWidget,
    );
  });
}
