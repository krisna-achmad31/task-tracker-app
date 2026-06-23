import 'package:equatable/equatable.dart';
import 'package:task_shared/task_shared.dart';

enum TaskListStatus { initial, loading, success, failure }

class TaskListState extends Equatable {
  const TaskListState({
    this.status = TaskListStatus.initial,
    this.tasks = const [],
    this.errorMessage,
    this.isOffline = false,
    this.isMutating = false,
  });

  final TaskListStatus status;
  final List<Task> tasks;
  final String? errorMessage;

  /// True when [tasks] came from local cache because the last network
  /// request failed - drives the OfflineBanner on the list page.
  final bool isOffline;

  /// True while a status-toggle (optimistic update) is in flight for any
  /// task in the list - used to disable repeated taps, not to block the
  /// whole screen (the optimistic update already updated the UI).
  final bool isMutating;

  bool get isEmpty => status == TaskListStatus.success && tasks.isEmpty;

  TaskListState copyWith({
    TaskListStatus? status,
    List<Task>? tasks,
    String? errorMessage,
    bool? isOffline,
    bool? isMutating,
  }) {
    return TaskListState(
      status: status ?? this.status,
      tasks: tasks ?? this.tasks,
      errorMessage: errorMessage,
      isOffline: isOffline ?? this.isOffline,
      isMutating: isMutating ?? this.isMutating,
    );
  }

  @override
  List<Object?> get props => [status, tasks, errorMessage, isOffline, isMutating];
}
