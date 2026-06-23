import 'package:task_shared/task_shared.dart';

/// Storage-agnostic contract for task persistence.
///
/// Routes and tests depend on this interface, never on
/// [FirestoreTaskRepository] directly - that's what lets us swap Firestore
/// for an in-memory fake in tests (see test/routes/) without touching a
/// single route handler.
abstract class TaskRepository {
  Future<List<Task>> getAll();
  Future<Task?> getById(String id);
  Future<Task> create({required String title, required String description});

  /// Returns the updated task, or null if [id] does not exist.
  Future<Task?> updateStatus(String id, TaskStatus status);
}
