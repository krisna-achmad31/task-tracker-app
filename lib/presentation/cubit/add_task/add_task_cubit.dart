import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_shared/task_shared.dart';

import '../../../core/network/app_exceptions.dart';
import '../../../domain/usecases/create_task.dart';
import 'add_task_state.dart';

class AddTaskCubit extends Cubit<AddTaskState> {
  AddTaskCubit({required CreateTask createTask})
      : _createTask = createTask,
        super(const AddTaskState());

  final CreateTask _createTask;

  /// Submits the form.
  ///
  /// Note: title/description are also validated client-side by the
  /// Form's own [TextFormField] validators (instant feedback, no round
  /// trip) using the *same* [Task.validateInput] rules from task_shared -
  /// this submit path is the safety net for cases the client check can't
  /// catch on its own (e.g. a duplicate-title business rule the backend
  /// might enforce later, or simply the server being the final authority).
  Future<void> submit({required String title, required String description}) async {
    emit(state.copyWith(status: AddTaskStatus.submitting, fieldErrors: const {}));

    try {
      final task = await _createTask(title: title, description: description);
      emit(state.copyWith(status: AddTaskStatus.success, createdTask: task));
    } on ValidationException catch (error) {
      emit(
        state.copyWith(
          status: AddTaskStatus.failure,
          fieldErrors: error.fieldErrors,
          errorMessage: error.message,
        ),
      );
    } on AppException catch (error) {
      emit(state.copyWith(status: AddTaskStatus.failure, errorMessage: error.message));
    } catch (_) {
      emit(
        state.copyWith(
          status: AddTaskStatus.failure,
          errorMessage: 'An unexpected error occurred. Please try again.',
        ),
      );
    }
  }
}
