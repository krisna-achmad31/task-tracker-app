import 'package:task_shared/task_shared.dart';

import '../../core/network/app_exceptions.dart';
import '../../domain/repositories/task_repository.dart';
import '../datasources/task_local_data_source.dart';
import '../datasources/task_remote_data_source.dart';

class TaskRepositoryImpl implements TaskRepository {
  TaskRepositoryImpl({
    required TaskRemoteDataSource remote,
    required TaskLocalDataSource local,
  })  : _remote = remote,
        _local = local;

  final TaskRemoteDataSource _remote;
  final TaskLocalDataSource _local;

  @override
  Future<List<Task>> getTasks() async {
    try {
      final tasks = await _remote.getTasks();
      await _local.cacheTasks(tasks);
      return tasks;
    } on NetworkException {
      final cached = _local.getCachedTasks();
      if (cached != null) {
        // Deliberately a *different* exception type, not the cached data
        // returned as if nothing happened - the Cubit needs to know this
        // came from cache so the UI can show an "offline" indicator
        // rather than silently presenting stale data as fresh.
        throw OfflineFallbackException(cached);
      }
      rethrow;
    }
  }

  @override
  Future<Task> getTaskById(String id) => _remote.getTaskById(id);

  @override
  Future<Task> createTask({required String title, required String description}) async {
    final task = await _remote.createTask(title: title, description: description);
    await _updateCacheWith(task);
    return task;
  }

  @override
  Future<Task> updateTaskStatus(String id, TaskStatus status) async {
    final updated = await _remote.updateTaskStatus(id, status);
    await _updateCacheWith(updated);
    return updated;
  }

  /// Keeps the cache reasonably fresh after a write, without forcing a
  /// full re-fetch: insert-or-replace [task] in whatever is currently
  /// cached. If nothing is cached yet there's nothing to keep in sync, so
  /// this is a no-op (the next successful getTasks() will populate it).
  Future<void> _updateCacheWith(Task task) async {
    final cached = _local.getCachedTasks();
    if (cached == null) return;

    final withoutTask = cached.where((existing) => existing.id != task.id);
    await _local.cacheTasks([task, ...withoutTask]);
  }
}
