import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/session.dart';
import '../models/study.dart';
import '../models/backlog_item.dart';
import '../models/goal.dart';
import '../repositories/data_repository.dart';
import 'package:uuid/uuid.dart';

final _uuid = Uuid();

final repositoryProvider = Provider<DataRepository>((ref) => DataRepository());

// Sessions
class SessionsNotifier extends StateNotifier<List<Session>> {
  final DataRepository _repo;

  SessionsNotifier(this._repo) : super(_repo.getSessions());

  Future<void> add(Session s) async {
    await _repo.saveSession(s);
    state = _repo.getSessions();
  }

  Future<void> delete(String id) async {
    await _repo.deleteSession(id);
    state = _repo.getSessions();
  }

  void reload() {
    state = _repo.getSessions();
  }
}

final sessionsProvider = StateNotifierProvider<SessionsNotifier, List<Session>>((ref) {
  return SessionsNotifier(ref.read(repositoryProvider));
});

// Studies
class StudiesNotifier extends StateNotifier<List<Study>> {
  final DataRepository _repo;

  StudiesNotifier(this._repo) : super(_repo.getStudies());

  Future<void> add(Study s) async {
    await _repo.saveStudy(s);
    state = _repo.getStudies();
  }

  Future<void> delete(String id) async {
    await _repo.deleteStudy(id);
    state = _repo.getStudies();
  }

  void reload() {
    state = _repo.getStudies();
  }
}

final studiesProvider = StateNotifierProvider<StudiesNotifier, List<Study>>((ref) {
  return StudiesNotifier(ref.read(repositoryProvider));
});

// Backlog
class BacklogNotifier extends StateNotifier<List<BacklogItem>> {
  final DataRepository _repo;

  BacklogNotifier(this._repo) : super(_repo.getBacklog());

  Future<void> add(BacklogItem item) async {
    await _repo.saveBacklogItem(item);
    state = _repo.getBacklog();
  }

  Future<void> toggle(String id) async {
    final item = state.firstWhere((b) => b.id == id);
    item.done = !item.done;
    item.doneAt = item.done ? DateTime.now() : null;
    await _repo.saveBacklogItem(item);
    state = _repo.getBacklog();
  }

  Future<void> delete(String id) async {
    await _repo.deleteBacklogItem(id);
    state = _repo.getBacklog();
  }

  void reload() {
    state = _repo.getBacklog();
  }
}

final backlogProvider = StateNotifierProvider<BacklogNotifier, List<BacklogItem>>((ref) {
  return BacklogNotifier(ref.read(repositoryProvider));
});

// Goal
class GoalNotifier extends StateNotifier<({Goal? active, List<Goal> history})> {
  final DataRepository _repo;

  GoalNotifier(this._repo)
      : super((active: _repo.getActiveGoal(), history: _repo.getGoalHistory()));

  Future<void> save(Goal g) async {
    final current = state.active;
    if (current != null) {
      await _repo.archiveGoal(current.id);
    }
    await _repo.saveGoal(g);
    state = (active: _repo.getActiveGoal(), history: _repo.getGoalHistory());
  }

  Future<void> archiveCurrent() async {
    final current = state.active;
    if (current == null) return;
    await _repo.archiveGoal(current.id);
    state = (active: _repo.getActiveGoal(), history: _repo.getGoalHistory());
  }

  void reload() {
    state = (active: _repo.getActiveGoal(), history: _repo.getGoalHistory());
  }
}

final goalProvider = StateNotifierProvider<GoalNotifier, ({Goal? active, List<Goal> history})>(
  (ref) => GoalNotifier(ref.read(repositoryProvider)),
);

// Helper to add note to backlog from session
Future<void> addSessionNoteToBacklog(WidgetRef ref, Session session) async {
  if (session.notes == null || session.notes!.isEmpty) return;
  final item = BacklogItem(
    id: _uuid.v4(),
    text: session.notes!,
    area: 'Review',
    priority: 'med',
    done: false,
    createdAt: DateTime.now(),
  );
  await ref.read(backlogProvider.notifier).add(item);
}
