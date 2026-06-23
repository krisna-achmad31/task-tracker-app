import 'package:task_shared/task_shared.dart';

import '../repositories/task_repository.dart';

class GetTaskDetail {
  const GetTaskDetail(this._repository);

  final TaskRepository _repository;

  Future<Task> call(String id) => _repository.getTaskById(id);
}
