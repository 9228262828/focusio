import 'package:flutter/material.dart';
import '../models/models.dart';

class SubjectForm extends StatefulWidget {
  final Subject? item;

  const SubjectForm({super.key, this.item});

  @override
  State<SubjectForm> createState() => _SubjectFormState();
}

class _SubjectFormState extends State<SubjectForm> {
  final key = GlobalKey<FormState>();
  late String name;
  late int goal;
  late int color;
  final colors = [0xFF4F46E5, 0xFF06B6D4, 0xFF22C55E, 0xFFF59E0B, 0xFFEF4444];

  @override
  void initState() {
    super.initState();
    name = widget.item?.name ?? '';
    goal = widget.item?.weeklyGoalMinutes ?? 300;
    color = widget.item?.colorValue ?? colors.first;
  }

  void save() {
    if (!(key.currentState?.validate() ?? false)) return;
    key.currentState!.save();
    Navigator.pop(
      context,
      widget.item == null
          ? Subject(
              id: DateTime.now().microsecondsSinceEpoch.toString(),
              name: name,
              colorValue: color,
              weeklyGoalMinutes: goal,
              createdAt: DateTime.now(),
            )
          : widget.item!.copyWith(
              name: name,
              colorValue: color,
              weeklyGoalMinutes: goal,
            ),
    );
  }

  @override
  Widget build(BuildContext c) => SafeArea(
    child: Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        MediaQuery.viewInsetsOf(c).bottom + 20,
      ),
      child: Form(
        key: key,
        child: ListView(
          shrinkWrap: true,
          children: [
            Text(
              widget.item == null ? 'Add subject' : 'Edit subject',
              style: Theme.of(c).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            TextFormField(
              initialValue: name,
              decoration: const InputDecoration(
                labelText: 'Subject name',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Enter a name' : null,
              onSaved: (v) => name = v!.trim(),
            ),
            const SizedBox(height: 16),
            Text('Weekly goal: $goal minutes'),
            Slider(
              value: goal.toDouble(),
              min: 60,
              max: 1200,
              divisions: 19,
              onChanged: (v) => setState(() => goal = v.round()),
            ),
            Wrap(
              spacing: 8,
              children: colors
                  .map(
                    (x) => InkWell(
                      onTap: () => setState(() => color = x),
                      child: CircleAvatar(
                        backgroundColor: Color(x),
                        child: x == color
                            ? const Icon(Icons.check, color: Colors.white)
                            : null,
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 20),
            FilledButton(onPressed: save, child: const Text('Save')),
          ],
        ),
      ),
    ),
  );
}

class TaskForm extends StatefulWidget {
  final StudyTask? item;
  final List<Subject> subjects;

  const TaskForm({super.key, this.item, required this.subjects});

  @override
  State<TaskForm> createState() => _TaskFormState();
}

class _TaskFormState extends State<TaskForm> {
  final key = GlobalKey<FormState>();
  late String title, notes;
  String? subjectId;
  DateTime? due;
  late int priority;

  @override
  void initState() {
    super.initState();
    title = widget.item?.title ?? '';
    notes = widget.item?.notes ?? '';
    subjectId = widget.item?.subjectId;
    due = widget.item?.dueDate;
    priority = widget.item?.priority ?? 2;
  }

  Future<void> pick() async {
    final x = await showDatePicker(
      context: context,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
      initialDate: due ?? DateTime.now(),
    );
    if (!mounted || x == null) return;
    setState(() => due = x);
  }

  void save() {
    if (!(key.currentState?.validate() ?? false)) return;
    key.currentState!.save();
    final x = widget.item == null
        ? StudyTask(
            id: DateTime.now().microsecondsSinceEpoch.toString(),
            title: title,
            notes: notes,
            subjectId: subjectId,
            dueDate: due,
            priority: priority,
            isCompleted: false,
            createdAt: DateTime.now(),
          )
        : widget.item!.copyWith(
            title: title,
            notes: notes,
            subjectId: subjectId,
            dueDate: due,
            priority: priority,
            clearSubject: subjectId == null,
            clearDueDate: due == null,
          );
    Navigator.pop(context, x);
  }

  @override
  Widget build(BuildContext c) => SafeArea(
    child: Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        MediaQuery.viewInsetsOf(c).bottom + 20,
      ),
      child: Form(
        key: key,
        child: ListView(
          shrinkWrap: true,
          children: [
            Text(
              widget.item == null ? 'Add task' : 'Edit task',
              style: Theme.of(c).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            TextFormField(
              initialValue: title,
              decoration: const InputDecoration(
                labelText: 'Task title',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Enter a title' : null,
              onSaved: (v) => title = v!.trim(),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String?>(
              initialValue: subjectId,
              decoration: const InputDecoration(
                labelText: 'Subject',
                border: OutlineInputBorder(),
              ),
              items: [
                const DropdownMenuItem(value: null, child: Text('No subject')),
                ...widget.subjects.map(
                  (s) => DropdownMenuItem(value: s.id, child: Text(s.name)),
                ),
              ],
              onChanged: (v) => subjectId = v,
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                due == null
                    ? 'No due date'
                    : '${due!.year}-${due!.month}-${due!.day}',
              ),
              trailing: IconButton(
                onPressed: pick,
                icon: const Icon(Icons.calendar_month),
              ),
            ),
            Text('Priority: $priority'),
            Slider(
              value: priority.toDouble(),
              min: 1,
              max: 3,
              divisions: 2,
              onChanged: (v) => setState(() => priority = v.round()),
            ),
            TextFormField(
              initialValue: notes,
              minLines: 3,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'Notes',
                border: OutlineInputBorder(),
              ),
              onSaved: (v) => notes = v?.trim() ?? '',
            ),
            const SizedBox(height: 20),
            FilledButton(onPressed: save, child: const Text('Save')),
          ],
        ),
      ),
    ),
  );
}
