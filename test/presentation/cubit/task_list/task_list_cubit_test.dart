import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:task_shared/task_shared.dart';
import 'package:task_tracker_app/core/network/app_exceptions.dart';
import 'package:task_tracker_app/domain/usecases/get_tasks.dart';
import 'package:task_tracker_app/domain/usecases/update_task_status.dart';
import 'package:task_tracker_app/presentation/cubit/task_list/task_list_cubit.dart';
import 'package:task_tracker_app/presentation/cubit/task_list/task_list_state.dart';

class _MockGetTasks extends Mock implements GetTasks {}

class _MockUpdateTaskStatus extends Mock implements UpdateTaskStatus {}

Task _buildTask({String id = 't1', TaskStatus status = TaskStatus.pending}) {
  final now = DateTime.utc(2026, 6, 1);
  return Task(
    id: id,
    title: 'Title $id',
    description: 'Description',
    status: status,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  setUpAll(() {
    registerFallbackValue(TaskStatus.pending);
  });

  late _MockGetTasks getTasks;
  late _MockUpdateTaskStatus updateTaskStatus;

  setUp(() {
    getTasks = _MockGetTasks();
    updateTaskStatus = _MockUpdateTaskStatus();
  });

  TaskListCubit buildCubit() => TaskListCubit(getTasks: getTasks, updateTaskStatus: updateTaskStatus);

  group('fetchTasks', () {
    blocTest<TaskListCubit, TaskListState>(
      'emits [loading, success] with tasks on success',
      build: buildCubit,
      setUp: () {
        when(() => getTasks()).thenAnswer((_) async => [_buildTask()]);
      },
      act: (cubit) => cubit.fetchTasks(),
      expect: () => [
        const TaskListState(status: TaskListStatus.loading),
        TaskListState(status: TaskListStatus.success, tasks: [_buildTask()]),
      ],
    );

    blocTest<TaskListCubit, TaskListState>(
      'emits [loading, failure] with the error message on AppException',
      build: buildCubit,
      setUp: () {
        when(() => getTasks()).thenThrow(const ServerException('boom'));
      },
      act: (cubit) => cubit.fetchTasks(),
      expect: () => [
        const TaskListState(status: TaskListStatus.loading),
        const TaskListState(status: TaskListStatus.failure, errorMessage: 'boom'),
      ],
    );

    blocTest<TaskListCubit, TaskListState>(
      'emits success with cached tasks and isOffline=true on OfflineFallbackException',
      build: buildCubit,
      setUp: () {
        when(() => getTasks()).thenThrow(OfflineFallbackException([_buildTask(id: 'cached')]));
      },
      act: (cubit) => cubit.fetchTasks(),
      expect: () => [
        const TaskListState(status: TaskListStatus.loading),
        TaskListState(
          status: TaskListStatus.success,
          tasks: [_buildTask(id: 'cached')],
          isOffline: true,
        ),
      ],
    );

    blocTest<TaskListCubit, TaskListState>(
      'does not re-emit loading when tasks are already present (quiet refresh)',
      build: buildCubit,
      seed: () => TaskListState(status: TaskListStatus.success, tasks: [_buildTask()]),
      setUp: () {
        when(() => getTasks()).thenAnswer((_) async => [_buildTask(status: TaskStatus.done)]);
      },
      act: (cubit) => cubit.fetchTasks(),
      expect: () => [
        TaskListState(status: TaskListStatus.success, tasks: [_buildTask(status: TaskStatus.done)]),
      ],
    );
  });

  group('toggleStatus', () {
    blocTest<TaskListCubit, TaskListState>(
      'optimistically flips status then reconciles with server response',
      build: buildCubit,
      seed: () => TaskListState(status: TaskListStatus.success, tasks: [_buildTask()]),
      setUp: () {
        when(() => updateTaskStatus('t1', TaskStatus.done))
            .thenAnswer((_) async => _buildTask(status: TaskStatus.done));
      },
      act: (cubit) => cubit.toggleStatus(_buildTask()),
      expect: () => [
        TaskListState(
          status: TaskListStatus.success,
          tasks: [_buildTask(status: TaskStatus.done)],
          isMutating: true,
        ),
        TaskListState(
          status: TaskListStatus.success,
          tasks: [_buildTask(status: TaskStatus.done)],
          isMutating: false,
        ),
      ],
    );

    blocTest<TaskListCubit, TaskListState>(
      'rolls back to the previous list and rethrows on failure',
      build: buildCubit,
      seed: () => TaskListState(status: TaskListStatus.success, tasks: [_buildTask()]),
      setUp: () {
        when(() => updateTaskStatus('t1', TaskStatus.done)).thenThrow(const ServerException());
      },
      act: (cubit) => cubit.toggleStatus(_buildTask()),
      errors: () => [isA<ServerException>()],
      expect: () => [
        TaskListState(
          status: TaskListStatus.success,
          tasks: [_buildTask(status: TaskStatus.done)],
          isMutating: true,
        ),
        TaskListState(status: TaskListStatus.success, tasks: [_buildTask()], isMutating: false),
      ],
    );
  });
}
