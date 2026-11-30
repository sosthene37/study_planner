import 'package:material_ui/material_ui.dart';

import 'database_helper.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DatabaseHelper.instance.initDatabase();
  runApp(const StudyPlannerApp());
}

class StudyPlannerApp extends StatelessWidget {
  const StudyPlannerApp({super.key, this.storage});

  final GoalStore? storage;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'My Study Planner',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: HomeScreen(storage: storage ?? DatabaseHelper.instance),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.storage});

  final GoalStore storage;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // LOGIC
  final List<Map<String, Object?>> _goals = [];
  final Set<int> _busyGoalIds = {};
  bool _isLoading = true;
  String? _loadError;

  int get _totalHours =>
      _goals.fold<int>(0, (total, goal) => total + (goal['hours'] as int));

  int get _completedGoals =>
      _goals.where((goal) => goal['done'] as bool).length;

  int get _remainingGoals =>
      _goals.where((goal) => !(goal['done'] as bool)).length;

  @override
  void initState() {
    super.initState();
    _loadGoals();
  }

  // LOGIC
  Future<void> _loadGoals() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    try {
      final savedGoals = await widget.storage.getGoals();
      if (!mounted) return;

      setState(() {
        _goals
          ..clear()
          ..addAll(savedGoals);
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _loadError = 'Could not load your study goals: $error';
        _isLoading = false;
      });
    }
  }

  // LOGIC
  Future<void> _openAddGoalScreen() async {
    final newGoal = await Navigator.push<Map<String, Object?>>(
      context,
      MaterialPageRoute<Map<String, Object?>>(
        builder: (_) => const AddGoalScreen(),
      ),
    );

    if (newGoal == null || !mounted) return;

    try {
      final id = await widget.storage.insertGoal(newGoal);
      if (!mounted) return;

      setState(() {
        _goals.add({...newGoal, 'id': id});
      });
    } catch (error) {
      _showMessage('Could not save this goal: $error');
    }
  }

  // LOGIC
  Future<void> _toggleGoal(Map<String, Object?> goal) async {
    final id = goal['id'] as int;
    if (!_busyGoalIds.add(id)) return;

    final isDone = !(goal['done'] as bool);
    setState(() {});

    try {
      await widget.storage.updateGoal(id, isDone);
      if (!mounted) return;

      setState(() {
        final index = _goals.indexWhere((item) => item['id'] == id);
        if (index != -1) _goals[index]['done'] = isDone;
      });
    } catch (error) {
      _showMessage('Could not update this goal: $error');
    } finally {
      _busyGoalIds.remove(id);
      if (mounted) setState(() {});
    }
  }

  // LOGIC
  Future<void> _deleteGoal(int id) async {
    if (!_busyGoalIds.add(id)) return;
    setState(() {});

    try {
      await widget.storage.deleteGoal(id);
      if (!mounted) return;

      setState(() {
        _goals.removeWhere((goal) => goal['id'] == id);
      });
    } catch (error) {
      _showMessage('Could not delete this goal: $error');
    } finally {
      _busyGoalIds.remove(id);
      if (mounted) setState(() {});
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // STATIC
      appBar: AppBar(title: const Text('My Study Planner'), centerTitle: true),
      body: _buildBody(),
      // STATIC
      floatingActionButton: _isLoading || _loadError != null
          ? null
          : FloatingActionButton(
              key: const ValueKey('add-goal-button'),
              // CONNECTION
              onPressed: _openAddGoalScreen,
              tooltip: 'Add study goal',
              child: const Icon(Icons.add),
            ),
    );
  }

  Widget _buildBody() {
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
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // STATIC
          Row(
            children: [
              Expanded(
                child: _SummaryCard(
                  label: 'Total hours',
                  value: _totalHours.toString(),
                  valueKey: const ValueKey('total-hours-value'),
                ),
              ),
              Expanded(
                child: _SummaryCard(
                  label: 'Completed goals',
                  value: _completedGoals.toString(),
                  valueKey: const ValueKey('completed-goals-value'),
                ),
              ),
              Expanded(
                child: _SummaryCard(
                  label: 'Remaining goals',
                  value: _remainingGoals.toString(),
                  valueKey: const ValueKey('remaining-goals-value'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // STATIC
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              'Study Goals',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 8),
          // STATIC
          Expanded(
            child: _goals.isEmpty
                ? const Center(
                    child: Text(
                      'No study goals yet. Tap + to add your first one!',
                      textAlign: TextAlign.center,
                    ),
                  )
                : ListView.builder(
                    itemCount: _goals.length,
                    itemBuilder: (context, index) {
                      final goal = _goals[index];
                      final id = goal['id'] as int;
                      final subject = goal['subject'] as String;
                      final isDone = goal['done'] as bool;
                      final isBusy = _busyGoalIds.contains(id);

                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: Checkbox(
                            key: ValueKey('toggle-goal-$id'),
                            value: isDone,
                            // CONNECTION
                            onChanged: isBusy ? null : (_) => _toggleGoal(goal),
                          ),
                          title: Text(
                            subject,
                            style: TextStyle(
                              decoration: isDone
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                            ),
                          ),
                          subtitle: Text('${goal['hours']} hours'),
                          trailing: IconButton(
                            tooltip: 'Delete $subject',
                            icon: const Icon(Icons.delete_outline),
                            onPressed: isBusy ? null : () => _deleteGoal(id),
                          ),
                          onTap: isBusy ? null : () => _toggleGoal(goal),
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

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.label,
    required this.value,
    required this.valueKey,
  });

  final String label;
  final String value;
  final Key valueKey;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        child: Column(
          children: [
            Text(
              value,
              key: valueKey,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 4),
            Text(label, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class AddGoalScreen extends StatefulWidget {
  const AddGoalScreen({super.key});

  @override
  State<AddGoalScreen> createState() => _AddGoalScreenState();
}

class _AddGoalScreenState extends State<AddGoalScreen> {
  // LOGIC
  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _hoursController = TextEditingController();
  String? _subjectError;
  String? _hoursError;

  @override
  void dispose() {
    _subjectController.dispose();
    _hoursController.dispose();
    super.dispose();
  }

  // LOGIC
  void _saveGoal() {
    final subject = _subjectController.text.trim();
    final hours = int.tryParse(_hoursController.text.trim());

    setState(() {
      _subjectError = subject.isEmpty ? 'Enter a subject.' : null;
      _hoursError = hours == null || hours < 1
          ? 'Enter a whole number greater than zero.'
          : null;
    });

    if (_subjectError != null || _hoursError != null) return;

    Navigator.pop<Map<String, Object?>>(context, {
      'subject': subject,
      'hours': hours!,
      'done': false,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // STATIC
      appBar: AppBar(title: const Text('Add a study goal')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              key: const ValueKey('subject-input'),
              controller: _subjectController,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: 'Subject',
                errorText: _subjectError,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              key: const ValueKey('hours-input'),
              controller: _hoursController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Study hours',
                errorText: _hoursError,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              key: const ValueKey('save-goal-button'),
              onPressed: _saveGoal,
              child: const Text('Save goal'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
          ],
        ),
      ),
    );
  }
}
