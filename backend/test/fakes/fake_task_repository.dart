import 'package:backend/src/repositories/task_repository.dart';
import 'package:task_shared/task_shared.dart';

/// Simple in-memory [TaskRepository] used across backend tests so we never
/// need a real (or emulated) Firestore instance just to test routing,
/// validation, and error-mapping logic.
class FakeTaskRepository implements TaskRepository {
  FakeTaskRepository([List<Task>? seed]) : _tasks = [...?seed];

  final List<Task> _tasks;
  int _autoId = 0;

  @override
  Future<List<Task>> getAll() async {
    final sorted = [..._tasks]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sorted;
  }

  @override
  Future<Task?> getById(String id) async {
    for (final task in _tasks) {
      if (task.id == id) return task;
    }
    return null;
  }

  @override
  Future<Task> create({required String title, required String description}) async {
    final now = DateTime.now().toUtc();
    final task = Task(
      id: 'fake-${_autoId++}',
      title: title,
      description: description,
      status: TaskStatus.pending,
      createdAt: now,
      updatedAt: now,
    );
    _tasks.add(task);
    return task;
  }

  @override
  Future<Task?> updateStatus(String id, TaskStatus status) async {
    final index = _tasks.indexWhere((task) => task.id == id);
    if (index == -1) return null;

    final updated = _tasks[index].copyWith(status: status, updatedAt: DateTime.now().toUtc());
    _tasks[index] = updated;
    return updated;
  }
}
