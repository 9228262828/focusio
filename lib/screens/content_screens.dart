import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/app_service.dart';
import '../widgets/forms.dart';

class SubjectsScreen extends StatelessWidget {
  final AppService service;

  const SubjectsScreen({super.key, required this.service});

  Future<void> form(BuildContext c, [Subject? x]) async {
    final r = await showModalBottomSheet<Subject>(
      context: c,
      isScrollControlled: true,
      builder: (_) => SubjectForm(item: x),
    );
    if (r == null) return;
    x == null ? await service.addSubject(r) : await service.updateSubject(r);
  }

  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(title: const Text('Subjects')),
    floatingActionButton: FloatingActionButton(
      onPressed: () => form(c),
      child: const Icon(Icons.add),
    ),
    body: service.subjects.isEmpty
        ? const Center(child: Text('No subjects yet'))
        : ListView(
            padding: const EdgeInsets.all(16),
            children: service.subjects
                .map(
                  (s) => Card(
                    child: ListTile(
                      leading: CircleAvatar(backgroundColor: s.color),
                      title: Text(s.name),
                      subtitle: Text('${s.weeklyGoalMinutes} min/week'),
                      trailing: PopupMenuButton<String>(
                        onSelected: (v) {
                          if (v == 'e') form(c, s);
                          if (v == 'd') service.deleteSubject(s.id);
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem(value: 'e', child: Text('Edit')),
                          PopupMenuItem(value: 'd', child: Text('Delete')),
                        ],
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
  );
}

class TasksScreen extends StatefulWidget {
  final AppService service;

  const TasksScreen({super.key, required this.service});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  String filter = 'Pending';

  Future<void> form([StudyTask? x]) async {
    final r = await showModalBottomSheet<StudyTask>(
      context: context,
      isScrollControlled: true,
      builder: (_) => TaskForm(item: x, subjects: widget.service.subjects),
    );
    if (!mounted || r == null) return;
    x == null
        ? await widget.service.addTask(r)
        : await widget.service.updateTask(r);
  }

  @override
  Widget build(BuildContext c) {
    final list = widget.service.tasks
        .where((t) => filter == 'Completed' ? t.isCompleted : !t.isCompleted)
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Tasks')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => form(),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'Pending', label: Text('Pending')),
                ButtonSegment(value: 'Completed', label: Text('Completed')),
              ],
              selected: {filter},
              onSelectionChanged: (v) => setState(() => filter = v.first),
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? const Center(child: Text('No tasks'))
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: list
                        .map(
                          (t) => Card(
                            child: ListTile(
                              leading: Checkbox(
                                value: t.isCompleted,
                                onChanged: (_) =>
                                    widget.service.toggleTask(t.id),
                              ),
                              title: Text(t.title),
                              subtitle: Text(t.notes),
                              trailing: PopupMenuButton<String>(
                                onSelected: (v) {
                                  if (v == 'e') form(t);
                                  if (v == 'd') widget.service.deleteTask(t.id);
                                },
                                itemBuilder: (_) => const [
                                  PopupMenuItem(
                                    value: 'e',
                                    child: Text('Edit'),
                                  ),
                                  PopupMenuItem(
                                    value: 'd',
                                    child: Text('Delete'),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
          ),
        ],
      ),
    );
  }
}

class StatisticsScreen extends StatelessWidget {
  final AppService service;

  const StatisticsScreen({super.key, required this.service});

  @override
  Widget build(BuildContext c) {
    final d = service.last7, m = d.fold<int>(1, (a, b) => b > a ? b : a);
    return Scaffold(
      appBar: AppBar(title: const Text('Statistics')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              _B('Total', '${service.totalMinutes}m'),
              _B('Sessions', '${service.sessions.length}'),
              _B('Streak', '${service.currentStreak}'),
              _B(
                'Tasks',
                '${service.tasks.where((e) => e.isCompleted).length}/${service.tasks.length}',
              ),
            ],
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                height: 180,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: d
                      .map(
                        (v) => Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(3),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Text('$v'),
                                Container(
                                  height: v == 0 ? 5 : 100 * v / m + 10,
                                  decoration: BoxDecoration(
                                    color: Theme.of(
                                      c,
                                    ).colorScheme.primaryContainer,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _B extends StatelessWidget {
  final String a, b;

  const _B(this.a, this.b);

  @override
  Widget build(BuildContext c) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(b, style: Theme.of(c).textTheme.headlineSmall),
          Text(a),
        ],
      ),
    ),
  );
}
