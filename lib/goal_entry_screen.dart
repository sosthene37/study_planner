import 'package:material_ui/material_ui.dart';

class GoalEntryScreen extends StatefulWidget {
  const GoalEntryScreen({super.key});

  @override
  State<GoalEntryScreen> createState() => _GoalEntryScreenState();
}

class _GoalEntryScreenState extends State<GoalEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _subject = TextEditingController();
  final _hours = TextEditingController();
  DateTime _date = DateTime.now();

  @override
  void dispose() {
    _subject.dispose();
    _hours.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(today.year, today.month, today.day),
      lastDate: DateTime(today.year + 5, 12, 31),
    );
    if (date != null && mounted) setState(() => _date = date);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop<Map<String, dynamic>>(context, {
      'subject': _subject.text.trim(),
      'hours': int.parse(_hours.text.trim()),
      'done': false,
      'dueDate': _date,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add a study goal')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _subject,
              decoration: const InputDecoration(labelText: 'Subject'),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter a subject.'
                  : null,
            ),
            TextFormField(
              controller: _hours,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Study hours'),
              validator: (value) {
                final hours = int.tryParse(value?.trim() ?? '');
                return hours == null || hours < 1
                    ? 'Enter a whole number greater than zero.'
                    : null;
              },
            ),
            ListTile(
              title: const Text('Due date'),
              subtitle: Text(
                MaterialLocalizations.of(context).formatMediumDate(_date),
              ),
              trailing: const Icon(Icons.calendar_today),
              onTap: _pickDate,
            ),
            FilledButton(onPressed: _save, child: const Text('Save goal')),
          ],
        ),
      ),
    );
  }
}
