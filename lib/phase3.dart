import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const StudyPlannerApp());
}

class StudyPlannerApp extends StatelessWidget {
  const StudyPlannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'My Study Planner',
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Map<String, dynamic>> goals = [
    {
      'subject': 'Mathematics',
      'hours': 4,
      'done': false,
      'dueDate': DateTime.now().add(const Duration(days: 4)),
    },
    {
      'subject': 'Physics',
      'hours': 3,
      'done': false,
      'dueDate': DateTime.now().add(const Duration(days: 2)),
    },
    {
      'subject': 'English',
      'hours': 2,
      'done': true,
      'dueDate': DateTime.now().add(const Duration(days: 6)),
    },
  ];

  void _sortGoalsByDueDate() {
    goals.sort(
      (first, second) => (first['dueDate'] as DateTime).compareTo(
        second['dueDate'] as DateTime,
      ),
    );
  }

  Future<void> addGoal() async {
    final today = DateTime.now();
    final firstDate = DateTime(today.year, today.month, today.day);
    final dueDate = await showDatePicker(
      context: context,
      initialDate: firstDate,
      firstDate: firstDate,
      lastDate: DateTime(today.year + 5, today.month, today.day),
      helpText: 'Select a due date for Sample Goal',
    );

    if (dueDate == null || !mounted) {
      return;
    }

    setState(() {
      goals.add({
        'subject': 'Sample Goal',
        'hours': 2,
        'done': false,
        'dueDate': dueDate,
      });
      _sortGoalsByDueDate();
    });
  }

  void toggleGoal(int index) {
    setState(() {
      goals[index]['done'] = !goals[index]['done'];
    });
  }

  void deleteGoal(int index) {
    setState(() {
      goals.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Study Planner'),
        centerTitle: true,
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              children: [
                Chip(
                  label: Text(
                    'Total hours: ${goals.fold<int>(0, (sum, g) => sum + (g['hours'] as int))}',
                  ),
                ),
                Chip(
                  label: Text(
                    'Completed: ${goals.where((g) => g['done'] == true).length}',
                  ),
                ),
                Chip(
                  label: Text(
                    'Remaining: ${goals.where((g) => g['done'] == false).length}',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              'Study Goals',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            Expanded(
              child: goals.isEmpty
                  ? const Center(child: Text('No study goals yet.'))
                  : ListView.builder(
                      itemCount: goals.length,
                      itemBuilder: (context, index) {
                        final goal = goals[index];
                        final dueDate = goal['dueDate'] as DateTime;

                        return Card(
                          elevation: 3,
                          margin: const EdgeInsets.only(bottom: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            leading: Checkbox(
                              value: goal['done'] as bool,

                              onChanged: (_) => toggleGoal(index),
                            ),
                            title: Text(
                              goal['subject'] as String,
                              style: TextStyle(
                                decoration: goal['done'] as bool
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text('${goal['hours']} Hours'),
                                Text(
                                  'Due ${MaterialLocalizations.of(context).formatMediumDate(dueDate)}',
                                ),
                              ],
                            ),
                            trailing: IconButton(
                              tooltip: 'Delete ${goal['subject']}',
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => deleteGoal(index),
                            ),
                            onTap: () => toggleGoal(index),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: addGoal,
        tooltip: 'Add study goal',
        child: const Icon(Icons.add),
      ),
    );
  }
}
