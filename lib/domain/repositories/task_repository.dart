import 'package:task_shared/task_shared.dart';

/// Storage/transport-agnostic contract for task data.
///
/// Usecases and Cubits depend on this interface, not on
/// [TaskRepositoryImpl] - that's what makes them testable with an
/// in-memory fake instead of a real Dio client.
abstract class TaskRepository {
  /// Throws [OfflineFallbackException] (carrying cached data) instead of
  /// a plain [NetworkException] when the network call fails but a
  /// previous successful fetch is cached - see TaskRepositoryImpl.
  Future<List<Task>> getTasks();

  Future<Task> getTaskById(String id);

  Future<Task> createTask({required String title, required String description});

  Future<Task> updateTaskStatus(String id, TaskStatus status);
}
