import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

class AppService extends ChangeNotifier {
  static const sKey = 'focusio_subjects',
      tKey = 'focusio_tasks',
      fKey = 'focusio_sessions',
      setKey = 'focusio_settings';
  List<Subject> subjects = [];
  List<StudyTask> tasks = [];
  List<FocusSession> sessions = [];
  AppSettings settings = const AppSettings();
  bool loaded = false;

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    subjects = _list(p.getString(sKey), Subject.fromJson);
    tasks = _list(p.getString(tKey), StudyTask.fromJson);
    sessions = _list(p.getString(fKey), FocusSession.fromJson);
    final x = p.getString(setKey);
    if (x != null)
      settings = AppSettings.fromJson(Map<String, dynamic>.from(jsonDecode(x)));
    loaded = true;
    notifyListeners();
  }

  List<T> _list<T>(String? raw, T Function(Map<String, dynamic>) maker) {
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List)
          .map((e) => maker(Map<String, dynamic>.from(e)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setString(
      sKey,
      jsonEncode(subjects.map((e) => e.toJson()).toList()),
    );
    await p.setString(tKey, jsonEncode(tasks.map((e) => e.toJson()).toList()));
    await p.setString(
      fKey,
      jsonEncode(sessions.map((e) => e.toJson()).toList()),
    );
    await p.setString(setKey, jsonEncode(settings.toJson()));
  }

  Future<void> addSubject(Subject x) async {
    subjects = [...subjects, x];
    await _save();
    notifyListeners();
  }

  Future<void> updateSubject(Subject x) async {
    subjects = subjects.map((e) => e.id == x.id ? x : e).toList();
    await _save();
    notifyListeners();
  }

  Future<void> deleteSubject(String id) async {
    subjects = subjects.where((e) => e.id != id).toList();
    tasks = tasks
        .map((e) => e.subjectId == id ? e.copyWith(clearSubject: true) : e)
        .toList();
    await _save();
    notifyListeners();
  }

  Future<void> addTask(StudyTask x) async {
    tasks = [...tasks, x];
    await _save();
    notifyListeners();
  }

  Future<void> updateTask(StudyTask x) async {
    tasks = tasks.map((e) => e.id == x.id ? x : e).toList();
    await _save();
    notifyListeners();
  }

  Future<void> toggleTask(String id) async {
    tasks = tasks
        .map((e) => e.id == id ? e.copyWith(isCompleted: !e.isCompleted) : e)
        .toList();
    await _save();
    notifyListeners();
  }

  Future<void> deleteTask(String id) async {
    tasks = tasks.where((e) => e.id != id).toList();
    await _save();
    notifyListeners();
  }

  Future<void> addSession(FocusSession x) async {
    sessions = [...sessions, x];
    await _save();
    notifyListeners();
  }

  Future<void> updateSettings(AppSettings x) async {
    settings = x;
    await _save();
    notifyListeners();
  }

  Future<void> clearAll() async {
    subjects = [];
    tasks = [];
    sessions = [];
    settings = const AppSettings();
    final p = await SharedPreferences.getInstance();
    await p.clear();
    notifyListeners();
  }

  int get todayMinutes {
    final n = DateTime.now();
    return sessions
        .where(
          (s) =>
              s.completedAt.year == n.year &&
              s.completedAt.month == n.month &&
              s.completedAt.day == n.day,
        )
        .fold(0, (a, b) => a + b.durationMinutes);
  }

  int get totalMinutes => sessions.fold(0, (a, b) => a + b.durationMinutes);

  int get currentStreak {
    final days = sessions
        .map(
          (s) => DateTime(
            s.completedAt.year,
            s.completedAt.month,
            s.completedAt.day,
          ),
        )
        .toSet();
    var d = DateTime.now();
    d = DateTime(d.year, d.month, d.day);
    if (!days.contains(d)) d = d.subtract(const Duration(days: 1));
    var c = 0;
    while (days.contains(d)) {
      c++;
      d = d.subtract(const Duration(days: 1));
    }
    return c;
  }

  List<int> get last7 => List.generate(7, (i) {
    final n = DateTime.now();
    final d = DateTime(n.year, n.month, n.day).subtract(Duration(days: 6 - i));
    return sessions
        .where(
          (s) =>
              DateTime(
                s.completedAt.year,
                s.completedAt.month,
                s.completedAt.day,
              ) ==
              d,
        )
        .fold(0, (a, b) => a + b.durationMinutes);
  });
}
