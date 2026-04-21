import 'package:hive_flutter/hive_flutter.dart';
import '../models/session.dart';
import '../models/study.dart';
import '../models/backlog_item.dart';
import '../models/goal.dart';

class DataRepository {
  static const _sessionsBox = 'sessions';
  static const _studiesBox = 'studies';
  static const _backlogBox = 'backlog';
  static const _goalsBox = 'goals';

  Box<Session> get sessions => Hive.box<Session>(_sessionsBox);
  Box<Study> get studies => Hive.box<Study>(_studiesBox);
  Box<BacklogItem> get backlog => Hive.box<BacklogItem>(_backlogBox);
  Box<Goal> get goals => Hive.box<Goal>(_goalsBox);

  static Future<void> init() async {
    Hive.registerAdapter(SessionAdapter());
    Hive.registerAdapter(StudyAdapter());
    Hive.registerAdapter(BacklogItemAdapter());
    Hive.registerAdapter(GoalAdapter());

    await Hive.openBox<Session>(_sessionsBox);
    await Hive.openBox<Study>(_studiesBox);
    await Hive.openBox<BacklogItem>(_backlogBox);
    await Hive.openBox<Goal>(_goalsBox);
  }

  // Sessions
  List<Session> getSessions() {
    final list = sessions.values.toList();
    list.sort((a, b) => a.date.compareTo(b.date));
    return list;
  }

  Future<void> saveSession(Session s) async {
    await sessions.put(s.id, s);
  }

  Future<void> deleteSession(String id) async {
    await sessions.delete(id);
  }

  // Studies
  List<Study> getStudies() {
    final list = studies.values.toList();
    list.sort((a, b) => a.date.compareTo(b.date));
    return list;
  }

  Future<void> saveStudy(Study s) async {
    await studies.put(s.id, s);
  }

  Future<void> deleteStudy(String id) async {
    await studies.delete(id);
  }

  // Backlog
  List<BacklogItem> getBacklog() {
    return backlog.values.toList();
  }

  Future<void> saveBacklogItem(BacklogItem item) async {
    await backlog.put(item.id, item);
  }

  Future<void> deleteBacklogItem(String id) async {
    await backlog.delete(id);
  }

  // Goals
  Goal? getActiveGoal() {
    try {
      return goals.values.firstWhere((g) => g.archivedAt == null);
    } catch (_) {
      return null;
    }
  }

  List<Goal> getGoalHistory() {
    final list = goals.values.where((g) => g.archivedAt != null).toList();
    list.sort((a, b) => b.archivedAt!.compareTo(a.archivedAt!));
    return list;
  }

  Future<void> saveGoal(Goal g) async {
    await goals.put(g.id, g);
  }

  Future<void> archiveGoal(String id) async {
    final g = goals.get(id);
    if (g != null) {
      g.archivedAt = DateTime.now();
      await g.save();
    }
  }

  // Export / Import
  Map<String, dynamic> exportAll() {
    return {
      'sessions': getSessions().map(_sessionToMap).toList(),
      'studies': getStudies().map(_studyToMap).toList(),
      'backlog': getBacklog().map(_backlogToMap).toList(),
      'goals': goals.values.toList().map(_goalToMap).toList(),
      'exportedAt': DateTime.now().toIso8601String(),
    };
  }

  Future<void> importAll(Map<String, dynamic> data) async {
    await sessions.clear();
    await studies.clear();
    await backlog.clear();
    await goals.clear();

    for (final m in (data['sessions'] as List? ?? [])) {
      final s = _sessionFromMap(m as Map<String, dynamic>);
      await sessions.put(s.id, s);
    }
    for (final m in (data['studies'] as List? ?? [])) {
      final s = _studyFromMap(m as Map<String, dynamic>);
      await studies.put(s.id, s);
    }
    for (final m in (data['backlog'] as List? ?? [])) {
      final b = _backlogFromMap(m as Map<String, dynamic>);
      await backlog.put(b.id, b);
    }
    for (final m in (data['goals'] as List? ?? [])) {
      final g = _goalFromMap(m as Map<String, dynamic>);
      await goals.put(g.id, g);
    }
  }

  Future<void> wipeAll() async {
    await sessions.clear();
    await studies.clear();
    await backlog.clear();
    await goals.clear();
  }

  // Serialization helpers
  Map<String, dynamic> _sessionToMap(Session s) => {
        'id': s.id,
        'date': s.date.toIso8601String(),
        'type': s.type,
        'volume': s.volume,
        'result': s.result,
        'tilt': s.tilt,
        'grade': s.grade,
        'notes': s.notes,
        'createdAt': s.createdAt.toIso8601String(),
      };

  Session _sessionFromMap(Map<String, dynamic> m) => Session(
        id: m['id'] as String,
        date: DateTime.parse(m['date'] as String),
        type: m['type'] as String,
        volume: m['volume'] as String?,
        result: (m['result'] as num?)?.toDouble(),
        tilt: (m['tilt'] as num).toInt(),
        grade: m['grade'] as String?,
        notes: m['notes'] as String?,
        createdAt: DateTime.parse(m['createdAt'] as String),
      );

  Map<String, dynamic> _studyToMap(Study s) => {
        'id': s.id,
        'date': s.date.toIso8601String(),
        'durationMinutes': s.durationMinutes,
        'area': s.area,
        'what': s.what,
        'insight': s.insight,
        'createdAt': s.createdAt.toIso8601String(),
      };

  Study _studyFromMap(Map<String, dynamic> m) => Study(
        id: m['id'] as String,
        date: DateTime.parse(m['date'] as String),
        durationMinutes: (m['durationMinutes'] as num).toInt(),
        area: m['area'] as String,
        what: m['what'] as String?,
        insight: m['insight'] as String?,
        createdAt: DateTime.parse(m['createdAt'] as String),
      );

  Map<String, dynamic> _backlogToMap(BacklogItem b) => {
        'id': b.id,
        'text': b.text,
        'area': b.area,
        'priority': b.priority,
        'done': b.done,
        'createdAt': b.createdAt.toIso8601String(),
        'doneAt': b.doneAt?.toIso8601String(),
      };

  BacklogItem _backlogFromMap(Map<String, dynamic> m) => BacklogItem(
        id: m['id'] as String,
        text: m['text'] as String,
        area: m['area'] as String,
        priority: m['priority'] as String,
        done: m['done'] as bool,
        createdAt: DateTime.parse(m['createdAt'] as String),
        doneAt: m['doneAt'] != null ? DateTime.parse(m['doneAt'] as String) : null,
      );

  Map<String, dynamic> _goalToMap(Goal g) => {
        'id': g.id,
        'title': g.title,
        'description': g.description,
        'area': g.area,
        'hours': g.hours,
        'createdAt': g.createdAt.toIso8601String(),
        'archivedAt': g.archivedAt?.toIso8601String(),
      };

  Goal _goalFromMap(Map<String, dynamic> m) => Goal(
        id: m['id'] as String,
        title: m['title'] as String,
        description: m['description'] as String?,
        area: m['area'] as String,
        hours: (m['hours'] as num).toDouble(),
        createdAt: DateTime.parse(m['createdAt'] as String),
        archivedAt: m['archivedAt'] != null ? DateTime.parse(m['archivedAt'] as String) : null,
      );
}
