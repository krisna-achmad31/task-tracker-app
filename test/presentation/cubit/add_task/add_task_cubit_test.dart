import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:task_shared/task_shared.dart';
import 'package:task_tracker_app/core/network/app_exceptions.dart';
import 'package:task_tracker_app/domain/usecases/create_task.dart';
import 'package:task_tracker_app/presentation/cubit/add_task/add_task_cubit.dart';
import 'package:task_tracker_app/presentation/cubit/add_task/add_task_state.dart';

class _MockCreateTask extends Mock implements CreateTask {}

Task _buildTask() {
  final now = DateTime.utc(2026, 6, 1);
  return Task(
    id: 't1',
    title: 'Title',
    description: 'Description',
    status: TaskStatus.pending,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  late _MockCreateTask createTask;

  setUp(() => createTask = _MockCreateTask());

  AddTaskCubit buildCubit() => AddTaskCubit(createTask: createTask);

  blocTest<AddTaskCubit, AddTaskState>(
    'emits [submitting, success] with the created task on success',
    build: buildCubit,
    setUp: () {
      when(() => createTask(title: 'Title', description: 'Description'))
          .thenAnswer((_) async => _buildTask());
    },
    act: (cubit) => cubit.submit(title: 'Title', description: 'Description'),
    expect: () => [
      const AddTaskState(status: AddTaskStatus.submitting),
      AddTaskState(status: AddTaskStatus.success, createdTask: _buildTask()),
    ],
  );

  blocTest<AddTaskCubit, AddTaskState>(
    'emits [submitting, failure] with field errors on ValidationException',
    build: buildCubit,
    setUp: () {
      when(() => createTask(title: '', description: 'Description')).thenThrow(
        const ValidationException({'title': 'Title is required'}),
      );
    },
    act: (cubit) => cubit.submit(title: '', description: 'Description'),
    expect: () => [
      const AddTaskState(status: AddTaskStatus.submitting),
      const AddTaskState(
        status: AddTaskStatus.failure,
        fieldErrors: {'title': 'Title is required'},
        errorMessage: 'Please check the form and try again.',
      ),
    ],
  );

  blocTest<AddTaskCubit, AddTaskState>(
    'emits [submitting, failure] with a generic message on NetworkException',
    build: buildCubit,
    setUp: () {
      when(() => createTask(title: 'Title', description: 'Description'))
          .thenThrow(const NetworkException());
    },
    act: (cubit) => cubit.submit(title: 'Title', description: 'Description'),
    expect: () => [
      const AddTaskState(status: AddTaskStatus.submitting),
      AddTaskState(status: AddTaskStatus.failure, errorMessage: const NetworkException().message),
    ],
  );
}
