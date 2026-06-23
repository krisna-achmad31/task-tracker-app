import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_shared/task_shared.dart';

import '../../../core/network/app_exceptions.dart';
import '../../../domain/usecases/get_task_detail.dart';
import '../../../domain/usecases/update_task_status.dart';
import 'task_detail_state.dart';

class TaskDetailCubit extends Cubit<TaskDetailState> {
  TaskDetailCubit({
    required GetTaskDetail getTaskDetail,
    required UpdateTaskStatus updateTaskStatus,
    Task? initialTask,
  })  : _getTaskDetail = getTaskDetail,
        _updateTaskStatus = updateTaskStatus,
        super(
          initialTask != null
              ? TaskDetailState(status: TaskDetailStatus.success, task: initialTask)
              : const TaskDetailState(),
        );

  final GetTaskDetail _getTaskDetail;
  final UpdateTaskStatus _updateTaskStatus;

  /// Fetches the latest version of the task from the API.
  ///
  /// Called even when the page was opened with the list item's [Task]
  /// already in hand (see constructor's `initialTask`) - that initial
  /// value lets the page render instantly with no spinner, but it could
  /// be stale (another client may have changed it), so this still hits
  /// GET /tasks/:id to confirm/refresh it in the background.
  Future<void> loadTask(String id) async {
    if (state.task == null) {
      emit(state.copyWith(status: TaskDetailStatus.loading));
    }

    try {
      final task = await _getTaskDetail(id);
      emit(state.copyWith(status: TaskDetailStatus.success, task: task));
    } on AppException catch (error) {
      // If we already have an initial task to show, prefer showing it
      // over a hard error screen - a failed background refresh shouldn't
      // nuke a perfectly readable detail view.
      if (state.task != null) return;
      emit(state.copyWith(status: TaskDetailStatus.failure, errorMessage: error.message));
    } catch (_) {
      if (state.task != null) return;
      emit(
        state.copyWith(
          status: TaskDetailStatus.failure,
          errorMessage: 'An unexpected error occurred.',
        ),
      );
    }
  }

  Future<void> toggleStatus() async {
    final current = state.task;
    if (current == null || state.isUpdatingStatus) return;

    final newStatus = current.status.isDone ? TaskStatus.pending : TaskStatus.done;
    emit(state.copyWith(isUpdatingStatus: true));

    try {
      final updated = await _updateTaskStatus(current.id, newStatus);
      emit(state.copyWith(task: updated, isUpdatingStatus: false));
    } catch (error) {
      emit(state.copyWith(isUpdatingStatus: false));
      rethrow;
    }
  }
}
