import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_shared/task_shared.dart';

import '../../../core/network/app_exceptions.dart';
import '../../../domain/usecases/get_tasks.dart';
import '../../../domain/usecases/update_task_status.dart';
import 'task_list_state.dart';

class TaskListCubit extends Cubit<TaskListState> {
  TaskListCubit({
    required GetTasks getTasks,
    required UpdateTaskStatus updateTaskStatus,
  })  : _getTasks = getTasks,
        _updateTaskStatus = updateTaskStatus,
        super(const TaskListState());

  final GetTasks _getTasks;
  final UpdateTaskStatus _updateTaskStatus;

  /// Initial load (called from the page's initState). Only shows the
  /// full-screen [LoadingView] when there's nothing on screen yet - if
  /// this is somehow called again while tasks are already present, it
  /// behaves like a quiet refresh instead of blanking the screen.
  Future<void> fetchTasks() async {
    if (state.tasks.isEmpty) {
      emit(state.copyWith(status: TaskListStatus.loading));
    }
    await _fetch();
  }

  /// Pull-to-refresh. Visual feedback is owned by [RefreshIndicator] in
  /// the UI, so this never touches `status` - it just re-fetches.
  Future<void> refresh() => _fetch();

  Future<void> _fetch() async {
    try {
      final tasks = await _getTasks();
      emit(state.copyWith(status: TaskListStatus.success, tasks: tasks, isOffline: false));
    } on OfflineFallbackException catch (error) {
      emit(
        state.copyWith(
          status: TaskListStatus.success,
          tasks: error.cachedTasks,
          isOffline: true,
        ),
      );
    } on AppException catch (error) {
      emit(state.copyWith(status: TaskListStatus.failure, errorMessage: error.message));
    } catch (_) {
      emit(
        state.copyWith(
          status: TaskListStatus.failure,
          errorMessage: 'An unexpected error occurred.',
        ),
      );
    }
  }

  /// Flips [task]'s status optimistically (UI updates instantly), then
  /// confirms with the server. On failure, rolls the list back to what it
  /// was before the tap and rethrows so the caller (the page) can show a
  /// SnackBar - the Cubit owns state consistency, the page owns how the
  /// failure is communicated to the user.
  Future<void> toggleStatus(Task task) async {
    final newStatus = task.status.isDone ? TaskStatus.pending : TaskStatus.done;
    final previousTasks = state.tasks;

    final optimisticTasks = [
      for (final existing in state.tasks)
        if (existing.id == task.id) existing.copyWith(status: newStatus) else existing,
    ];

    emit(state.copyWith(tasks: optimisticTasks, isMutating: true));

    try {
      final updated = await _updateTaskStatus(task.id, newStatus);
      final reconciled = [
        for (final existing in state.tasks)
          if (existing.id == updated.id) updated else existing,
      ];
      emit(state.copyWith(tasks: reconciled, isMutating: false));
    } catch (error) {
      emit(state.copyWith(tasks: previousTasks, isMutating: false));
      rethrow;
    }
  }
}
