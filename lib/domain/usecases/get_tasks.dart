import 'package:task_shared/task_shared.dart';

import '../repositories/task_repository.dart';

/// Intentionally thin for this app's scope - there's no extra business
/// rule beyond "ask the repository for everything". It still earns its
/// place as a separate class (rather than calling the repository
/// directly from the Cubit) because it's the seam where real business
/// logic would land later - e.g. "exclude archived tasks" or "sort done
/// tasks last" - without that logic leaking into the Cubit or the
/// repository implementation.
class GetTasks {
  const GetTasks(this._repository);

  final TaskRepository _repository;

  Future<List<Task>> call() => _repository.getTasks();
}
