import 'package:equatable/equatable.dart';
import 'package:task_shared/task_shared.dart';

enum TaskDetailStatus { loading, success, failure }

class TaskDetailState extends Equatable {
  const TaskDetailState({
    this.status = TaskDetailStatus.loading,
    this.task,
    this.errorMessage,
    this.isUpdatingStatus = false,
  });

  final TaskDetailStatus status;
  final Task? task;
  final String? errorMessage;

  /// True while a status-toggle request is in flight, so the toggle
  /// button can show a spinner and ignore repeated taps.
  final bool isUpdatingStatus;

  TaskDetailState copyWith({
    TaskDetailStatus? status,
    Task? task,
    String? errorMessage,
    bool? isUpdatingStatus,
  }) {
    return TaskDetailState(
      status: status ?? this.status,
      task: task ?? this.task,
      errorMessage: errorMessage,
      isUpdatingStatus: isUpdatingStatus ?? this.isUpdatingStatus,
    );
  }

  @override
  List<Object?> get props => [status, task, errorMessage, isUpdatingStatus];
}
