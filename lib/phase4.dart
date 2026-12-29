import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import 'goal_entry_screen.dart';

import 'package:shared_preferences/shared_preferences.dart';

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
  static const _storageKey = 'study_planner_goals';

  final SharedPreferencesAsync _preferences = SharedPreferencesAsync();
  List<Map<String, dynamic>> goals = [];
  Future<void> _saveQueue = Future<void>.value();
  bool _isLoading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadGoals();
  }

  List<Map<String, dynamic>> _createInitialGoals() {
    final today = DateTime.now();
    return [
      {
        'subject': 'Mathematics',
        'hours': 4,
        'done': false,
        'dueDate': today.add(const Duration(days: 4)),
      },
      {
        'subject': 'Physics',
        'hours': 3,
        'done': false,
        'dueDate': today.add(const Duration(days: 2)),
      },
      {
        'subject': 'English',
        'hours': 2,
        'done': true,
        'dueDate': today.add(const Duration(days: 6)),
      },
    ]..sort(
      (first, second) => (first['dueDate'] as DateTime).compareTo(
        second['dueDate'] as DateTime,
      ),
    );
  }

  List<Map<String, dynamic>> _decodeGoals(String savedGoals) {
    final decoded = jsonDecode(savedGoals);
    if (decoded is! List) {
      throw const FormatException('Saved goals must be a list.');
    }

    return decoded.map<Map<String, dynamic>>((item) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('A saved goal has an invalid format.');
      }

      final subject = item['subject'];
      final hours = item['hours'];
      final done = item['done'];
      final dueDateValue = item['dueDate'];

      if (subject is! String ||
          hours is! int ||
          done is! bool ||
          dueDateValue is! String) {
        throw const FormatException('A saved goal is missing valid fields.');
      }

      final dueDate = DateTime.tryParse(dueDateValue);
      if (dueDate == null) {
        throw const FormatException('A saved goal has an invalid due date.');
      }

      return {
        'subject': subject,
        'hours': hours,
        'done': done,
        'dueDate': dueDate,
      };
    }).toList()..sort(
      (first, second) => (first['dueDate'] as DateTime).compareTo(
        second['dueDate'] as DateTime,
      ),
    );
  }

  Future<void> _loadGoals() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    try {
      final savedGoals = await _preferences.getString(_storageKey);
      final loadedGoals = savedGoals == null
          ? _createInitialGoals()
          : _decodeGoals(savedGoals);

      if (!mounted) return;

      setState(() {
        goals = loadedGoals;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _loadError = 'Could not load saved goals: $error';
        _isLoading = false;
      });
    }
  }

  void _saveGoals() {
    final serializedGoals = jsonEncode(
      goals.map((goal) {
        return {
          ...goal,
          'dueDate': (goal['dueDate'] as DateTime).toIso8601String(),
        };
      }).toList(),
    );

    final save = _saveQueue.then(
      (_) => _preferences.setString(_storageKey, serializedGoals),
    );
    _saveQueue = save.then<void>(
      (_) {},
      onError: (Object error, StackTrace stackTrace) {
        if (!mounted) return;

        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text('Could not save goals: $error')),
          );
      },
    );
  }

  void _sortGoalsByDueDate() {
    goals.sort(
      (first, second) => (first['dueDate'] as DateTime).compareTo(
        second['dueDate'] as DateTime,
      ),
    );
  }

  Future<void> addGoal() async {
    final goal = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (_) => const GoalEntryScreen()),
    );
    if (goal == null || !mounted) return;
    setState(() {
      goals.add(goal);
      _sortGoalsByDueDate();
    });
    _saveGoals();
  }

  void toggleGoal(int index) {
    setState(() {
      goals[index]['done'] = !goals[index]['done'];
    });
    _saveGoals();
  }

  void deleteGoal(int index) {
    setState(() {
      goals.removeAt(index);
    });
    _saveGoals();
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
      body: _buildBody(context),

      floatingActionButton: _isLoading || _loadError != null
          ? null
          : FloatingActionButton(
              onPressed: addGoal,
              tooltip: 'Add study goal',
              child: const Icon(Icons.add),
            ),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_loadError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 40),
              const SizedBox(height: 12),
              Text(_loadError!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _loadGoals,
                child: const Text('Try again'),
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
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
          // CONNECTION
          Expanded(
            child: ListView.builder(
              itemCount: goals.length,
              itemBuilder: (context, index) {
                final goal = goals[index];
                final dueDate = goal['dueDate'] as DateTime;
                final subject = goal['subject'] as String;
                final isDone = goal['done'] as bool;

                return Card(
                  elevation: 3,
                  margin: const EdgeInsets.only(bottom: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: Checkbox(
                      value: isDone,
                      // CONNECTION
                      onChanged: (_) => toggleGoal(index),
                    ),
                    title: Text(
                      subject,
                      style: TextStyle(
                        decoration: isDone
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
                      tooltip: 'Delete $subject',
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
    );
  }
}
