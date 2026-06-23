import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:task_shared/task_shared.dart';
import 'package:task_tracker_app/domain/usecases/get_tasks.dart';
import 'package:task_tracker_app/domain/usecases/update_task_status.dart';
import 'package:task_tracker_app/presentation/cubit/task_list/task_list_cubit.dart';
import 'package:task_tracker_app/presentation/pages/task_list_page.dart';

class _MockGetTasks extends Mock implements GetTasks {}

class _MockUpdateTaskStatus extends Mock implements UpdateTaskStatus {}

Task _buildTask({String id = 't1', TaskStatus status = TaskStatus.pending}) {
  final now = DateTime.utc(2026, 6, 1);
  return Task(
    id: id,
    title: 'Write the README',
    description: 'Explain the architecture decisions',
    status: status,
    createdAt: now,
    updatedAt: now,
  );
}

Widget _wrap(TaskListCubit cubit) {
  return MaterialApp(
    home: BlocProvider<TaskListCubit>.value(value: cubit, child: const TaskListPage()),
  );
}

void main() {
  late _MockGetTasks getTasks;
  late _MockUpdateTaskStatus updateTaskStatus;

  setUp(() {
    getTasks = _MockGetTasks();
    updateTaskStatus = _MockUpdateTaskStatus();
  });

  testWidgets('shows a loading indicator while tasks are being fetched', (tester) async {
    when(() => getTasks()).thenAnswer((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 100));
      return <Task>[];
    });
    final cubit = TaskListCubit(getTasks: getTasks, updateTaskStatus: updateTaskStatus);

    await tester.pumpWidget(_wrap(cubit));
    await tester.pump(); // let initState's fetchTasks() kick off

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpAndSettle();
  });

  testWidgets('shows the empty state when there are no tasks', (tester) async {
    when(() => getTasks()).thenAnswer((_) async => <Task>[]);
    final cubit = TaskListCubit(getTasks: getTasks, updateTaskStatus: updateTaskStatus);

    await tester.pumpWidget(_wrap(cubit));
    await tester.pumpAndSettle();

    expect(find.textContaining('No tasks yet'), findsOneWidget);
  });

  testWidgets('renders task title, description, and status badge when tasks exist', (tester) async {
    when(() => getTasks()).thenAnswer((_) async => [_buildTask()]);
    final cubit = TaskListCubit(getTasks: getTasks, updateTaskStatus: updateTaskStatus);

    await tester.pumpWidget(_wrap(cubit));
    await tester.pumpAndSettle();

    expect(find.text('Write the README'), findsOneWidget);
    expect(find.text('Explain the architecture decisions'), findsOneWidget);
    expect(find.text('Pending'), findsOneWidget);
  });

  testWidgets('shows an error state with a retry button on failure', (tester) async {
    when(() => getTasks()).thenThrow(Exception('network down'));
    final cubit = TaskListCubit(getTasks: getTasks, updateTaskStatus: updateTaskStatus);

    await tester.pumpWidget(_wrap(cubit));
    await tester.pumpAndSettle();

    expect(find.text('Retry'), findsOneWidget);
  });
}
