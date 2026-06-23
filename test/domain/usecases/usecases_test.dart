import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:task_shared/task_shared.dart';
import 'package:task_tracker_app/domain/repositories/task_repository.dart';
import 'package:task_tracker_app/domain/usecases/create_task.dart';
import 'package:task_tracker_app/domain/usecases/get_task_detail.dart';
import 'package:task_tracker_app/domain/usecases/get_tasks.dart';
import 'package:task_tracker_app/domain/usecases/update_task_status.dart';

class _MockTaskRepository extends Mock implements TaskRepository {}

Task _buildTask({String id = 't1', TaskStatus status = TaskStatus.pending}) {
  final now = DateTime.utc(2026, 6, 1);
  return Task(
    id: id,
    title: 'Title',
    description: 'Description',
    status: status,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  late _MockTaskRepository repository;

  setUp(() => repository = _MockTaskRepository());

  test('GetTasks delegates to repository.getTasks()', () async {
    final tasks = [_buildTask()];
    when(() => repository.getTasks()).thenAnswer((_) async => tasks);

    final result = await GetTasks(repository)();

    expect(result, tasks);
    verify(() => repository.getTasks()).called(1);
  });

  test('GetTaskDetail delegates to repository.getTaskById()', () async {
    final task = _buildTask();
    when(() => repository.getTaskById('t1')).thenAnswer((_) async => task);

    final result = await GetTaskDetail(repository)('t1');

    expect(result, task);
    verify(() => repository.getTaskById('t1')).called(1);
  });

  test('CreateTask delegates to repository.createTask()', () async {
    final task = _buildTask();
    when(() => repository.createTask(title: 'Title', description: 'Description'))
        .thenAnswer((_) async => task);

    final result = await CreateTask(repository)(title: 'Title', description: 'Description');

    expect(result, task);
    verify(() => repository.createTask(title: 'Title', description: 'Description')).called(1);
  });

  test('UpdateTaskStatus delegates to repository.updateTaskStatus()', () async {
    final task = _buildTask(status: TaskStatus.done);
    when(() => repository.updateTaskStatus('t1', TaskStatus.done)).thenAnswer((_) async => task);

    final result = await UpdateTaskStatus(repository)('t1', TaskStatus.done);

    expect(result, task);
    verify(() => repository.updateTaskStatus('t1', TaskStatus.done)).called(1);
  });
}
