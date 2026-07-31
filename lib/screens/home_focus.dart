import 'dart:async';
import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/app_service.dart';

class HomeScreen extends StatelessWidget {
  final AppService service;
  final VoidCallback goFocus;

  const HomeScreen({super.key, required this.service, required this.goFocus});

  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(title: const Text('Focusio')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Study smarter. Stay focused.',
          style: Theme.of(
            c,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const Icon(Icons.timer_outlined, size: 44),
                Text(
                  '${service.todayMinutes} minutes today',
                  style: Theme.of(c).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: goFocus,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Start focus session'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _S(
              'Streak',
              '${service.currentStreak}',
              Icons.local_fire_department_outlined,
            ),
            const SizedBox(width: 8),
            _S('Total', '${service.totalMinutes}m', Icons.insights_outlined),
            const SizedBox(width: 8),
            _S('Sessions', '${service.sessions.length}', Icons.bolt_outlined),
          ],
        ),
        const SizedBox(height: 20),
        Text('Pending tasks', style: Theme.of(c).textTheme.titleLarge),
        ...service.tasks
            .where((e) => !e.isCompleted)
            .take(4)
            .map(
              (t) => Card(
                child: ListTile(
                  title: Text(t.title),
                  subtitle: Text(
                    t.dueDate == null
                        ? 'No due date'
                        : '${t.dueDate!.year}-${t.dueDate!.month}-${t.dueDate!.day}',
                  ),
                ),
              ),
            ),
      ],
    ),
  );
}

class _S extends StatelessWidget {
  final String a, b;
  final IconData i;

  const _S(this.a, this.b, this.i);

  @override
  Widget build(BuildContext c) => Expanded(
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(i),
            Text(b, style: Theme.of(c).textTheme.titleLarge),
            Text(a),
          ],
        ),
      ),
    ),
  );
}

class FocusScreen extends StatefulWidget {
  final AppService service;

  const FocusScreen({super.key, required this.service});

  @override
  State<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends State<FocusScreen> {
  Timer? timer;
  int total = 0, left = 0;
  bool running = false;
  String? subjectId;

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Future<void> setup() async {
    int mins = widget.service.settings.focusMinutes;
    String? sub = subjectId;
    final r = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, setM) => Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String?>(
                initialValue: sub,
                items: [
                  const DropdownMenuItem(
                    value: null,
                    child: Text('No subject'),
                  ),
                  ...widget.service.subjects.map(
                    (s) => DropdownMenuItem(value: s.id, child: Text(s.name)),
                  ),
                ],
                onChanged: (v) => setM(() => sub = v),
              ),
              Text('Duration: $mins minutes'),
              Slider(
                value: mins.toDouble(),
                min: 5,
                max: 120,
                divisions: 23,
                onChanged: (v) => setM(() => mins = v.round()),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(c, {'m': mins, 's': sub}),
                child: const Text('Start'),
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted || r == null) return;
    timer?.cancel();
    setState(() {
      total = r['m'];
      left = total * 60;
      subjectId = r['s'];
      running = false;
    });
  }

  void play() {
    if (left <= 0) return;
    timer?.cancel();
    setState(() => running = true);
    timer = Timer.periodic(const Duration(seconds: 1), (t) async {
      if (!mounted) return;
      if (left <= 1) {
        t.cancel();
        await widget.service.addSession(
          FocusSession(
            id: DateTime.now().microsecondsSinceEpoch.toString(),
            subjectId: subjectId,
            taskId: null,
            durationMinutes: total,
            completedAt: DateTime.now(),
          ),
        );
        if (!mounted) return;
        setState(() {
          left = 0;
          running = false;
        });
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Session completed')));
      } else
        setState(() => left--);
    });
  }

  String get txt =>
      '${(left ~/ 60).toString().padLeft(2, '0')}:${(left % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(title: const Text('Focus')),
    body: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            left == 0 ? 'Ready to focus?' : txt,
            style: Theme.of(c).textTheme.displayLarge,
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 10,
            children: [
              FilledButton(onPressed: setup, child: const Text('Set up')),
              if (left > 0)
                FilledButton(
                  onPressed: running
                      ? () {
                          timer?.cancel();
                          setState(() => running = false);
                        }
                      : play,
                  child: Text(running ? 'Pause' : 'Start'),
                ),
              if (left > 0)
                OutlinedButton(
                  onPressed: () {
                    timer?.cancel();
                    setState(() {
                      left = total * 60;
                      running = false;
                    });
                  },
                  child: const Text('Reset'),
                ),
            ],
          ),
        ],
      ),
    ),
  );
}
