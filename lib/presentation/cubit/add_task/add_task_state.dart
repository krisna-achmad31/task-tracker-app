import 'package:equatable/equatable.dart';
import 'package:task_shared/task_shared.dart';

enum AddTaskStatus { initial, submitting, success, failure }

class AddTaskState extends Equatable {
  const AddTaskState({
    this.status = AddTaskStatus.initial,
    this.fieldErrors = const {},
    this.errorMessage,
    this.createdTask,
  });

  final AddTaskStatus status;

  /// Field-level errors from the backend (ValidationException), keyed by
  /// field name ("title", "description") - rendered as the TextFormField's
  /// errorText so server-side validation surfaces exactly like client-side
  /// validation does, instead of a generic banner.
  final Map<String, String> fieldErrors;
  final String? errorMessage;
  final Task? createdTask;

  AddTaskState copyWith({
    AddTaskStatus? status,
    Map<String, String>? fieldErrors,
    String? errorMessage,
    Task? createdTask,
  }) {
    return AddTaskState(
      status: status ?? this.status,
      fieldErrors: fieldErrors ?? const {},
      errorMessage: errorMessage,
      createdTask: createdTask ?? this.createdTask,
    );
  }

  @override
  List<Object?> get props => [status, fieldErrors, errorMessage, createdTask];
}
