import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:task_shared/task_shared.dart';
import 'package:task_tracker_app/core/network/app_exceptions.dart';
import 'package:task_tracker_app/domain/usecases/get_task_detail.dart';
import 'package:task_tracker_app/domain/usecases/update_task_status.dart';
import 'package:task_tracker_app/presentation/cubit/task_detail/task_detail_cubit.dart';
import 'package:task_tracker_app/presentation/cubit/task_detail/task_detail_state.dart';

class _MockGetTaskDetail extends Mock implements GetTaskDetail {}

class _MockUpdateTaskStatus extends Mock implements UpdateTaskStatus {}

Task _buildTask({TaskStatus status = TaskStatus.pending}) {
  final now = DateTime.utc(2026, 6, 1);
  return Task(
    id: 't1',
    title: 'Title',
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

  late _MockGetTaskDetail getTaskDetail;
  late _MockUpdateTaskStatus updateTaskStatus;

  setUp(() {
    getTaskDetail = _MockGetTaskDetail();
    updateTaskStatus = _MockUpdateTaskStatus();
  });

  group('loadTask', () {
    blocTest<TaskDetailCubit, TaskDetailState>(
      'emits [loading, success] when constructed without an initial task',
      build: () => TaskDetailCubit(getTaskDetail: getTaskDetail, updateTaskStatus: updateTaskStatus),
      setUp: () {
        when(() => getTaskDetail('t1')).thenAnswer((_) async => _buildTask());
      },
      act: (cubit) => cubit.loadTask('t1'),
      expect: () => [
        const TaskDetailState(status: TaskDetailStatus.loading),
        TaskDetailState(status: TaskDetailStatus.success, task: _buildTask()),
      ],
    );

    blocTest<TaskDetailCubit, TaskDetailState>(
      'refreshes quietly (no loading flash) when an initial task is already present',
      build: () => TaskDetailCubit(
        getTaskDetail: getTaskDetail,
        updateTaskStatus: updateTaskStatus,
        initialTask: _buildTask(),
      ),
      setUp: () {
        when(() => getTaskDetail('t1')).thenAnswer((_) async => _buildTask(status: TaskStatus.done));
      },
      act: (cubit) => cubit.loadTask('t1'),
      expect: () => [
        TaskDetailState(status: TaskDetailStatus.success, task: _buildTask(status: TaskStatus.done)),
      ],
    );

    blocTest<TaskDetailCubit, TaskDetailState>(
      'keeps showing the initial task instead of an error if a background refresh fails',
      build: () => TaskDetailCubit(
        getTaskDetail: getTaskDetail,
        updateTaskStatus: updateTaskStatus,
        initialTask: _buildTask(),
      ),
      setUp: () {
        when(() => getTaskDetail('t1')).thenThrow(const ServerException());
      },
      act: (cubit) => cubit.loadTask('t1'),
      expect: () => <TaskDetailState>[],
    );
  });

  group('toggleStatus', () {
    blocTest<TaskDetailCubit, TaskDetailState>(
      'updates the task in place on success',
      build: () => TaskDetailCubit(
        getTaskDetail: getTaskDetail,
        updateTaskStatus: updateTaskStatus,
        initialTask: _buildTask(),
      ),
      setUp: () {
        when(() => updateTaskStatus('t1', TaskStatus.done))
            .thenAnswer((_) async => _buildTask(status: TaskStatus.done));
      },
      act: (cubit) => cubit.toggleStatus(),
      expect: () => [
        TaskDetailState(status: TaskDetailStatus.success, task: _buildTask(), isUpdatingStatus: true),
        TaskDetailState(
          status: TaskDetailStatus.success,
          task: _buildTask(status: TaskStatus.done),
          isUpdatingStatus: false,
        ),
      ],
    );

    blocTest<TaskDetailCubit, TaskDetailState>(
      'resets isUpdatingStatus and rethrows on failure',
      build: () => TaskDetailCubit(
        getTaskDetail: getTaskDetail,
        updateTaskStatus: updateTaskStatus,
        initialTask: _buildTask(),
      ),
      setUp: () {
        when(() => updateTaskStatus('t1', TaskStatus.done)).thenThrow(const ServerException());
      },
      act: (cubit) => cubit.toggleStatus(),
      errors: () => [isA<ServerException>()],
      expect: () => [
        TaskDetailState(status: TaskDetailStatus.success, task: _buildTask(), isUpdatingStatus: true),
        TaskDetailState(status: TaskDetailStatus.success, task: _buildTask(), isUpdatingStatus: false),
      ],
    );
  });
}
