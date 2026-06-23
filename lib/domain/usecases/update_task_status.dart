import 'package:task_shared/task_shared.dart';

import '../repositories/task_repository.dart';

class UpdateTaskStatus {
  const UpdateTaskStatus(this._repository);

  final TaskRepository _repository;

  Future<Task> call(String id, TaskStatus status) => _repository.updateTaskStatus(id, status);
}
