import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_shared/task_shared.dart';

import '../../core/widgets/primary_button.dart';
import '../../domain/usecases/create_task.dart';
import '../cubit/add_task/add_task_cubit.dart';
import '../cubit/add_task/add_task_state.dart';

class AddTaskPage extends StatelessWidget {
  const AddTaskPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AddTaskCubit(createTask: context.read<CreateTask>()),
      child: const _AddTaskForm(),
    );
  }
}

class _AddTaskForm extends StatefulWidget {
  const _AddTaskForm();

  @override
  State<_AddTaskForm> createState() => _AddTaskFormState();
}

class _AddTaskFormState extends State<_AddTaskForm> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  /// Field errors returned by the backend after a failed submit. Checked
  /// as a fallback inside the validators below, *after* the client-side
  /// rule from [Task.validateInput] - see AddTaskCubit.submit doc comment
  /// for why both layers validate.
  Map<String, String> _serverFieldErrors = const {};

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  String? _validateTitle(String? value) {
    final clientError = Task.validateInput(
      title: value,
      description: _descriptionController.text,
    ).fieldErrors['title'];
    return clientError ?? _serverFieldErrors['title'];
  }

  String? _validateDescription(String? value) {
    final clientError = Task.validateInput(
      title: _titleController.text,
      description: value,
    ).fieldErrors['description'];
    return clientError ?? _serverFieldErrors['description'];
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AddTaskCubit>().submit(
          title: _titleController.text,
          description: _descriptionController.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AddTaskCubit, AddTaskState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status == AddTaskStatus.success) {
          Navigator.of(context).pop(true);
          return;
        }

        if (state.status == AddTaskStatus.failure) {
          if (state.fieldErrors.isNotEmpty) {
            setState(() => _serverFieldErrors = state.fieldErrors);
            _formKey.currentState?.validate();
          } else if (state.errorMessage != null) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.errorMessage!)));
          }
        }
      },
      builder: (context, state) {
        final isSubmitting = state.status == AddTaskStatus.submitting;

        return Scaffold(
          appBar: AppBar(title: const Text('Add Task')),
          body: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextFormField(
                  controller: _titleController,
                  enabled: !isSubmitting,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    hintText: 'e.g. Write project README',
                  ),
                  validator: _validateTitle,
                  onChanged: (_) {
                    if (_serverFieldErrors.containsKey('title')) {
                      setState(() => _serverFieldErrors = {..._serverFieldErrors}..remove('title'));
                    }
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descriptionController,
                  enabled: !isSubmitting,
                  minLines: 4,
                  maxLines: 6,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    hintText: 'Add a few details about this task',
                    alignLabelWithHint: true,
                  ),
                  validator: _validateDescription,
                  onChanged: (_) {
                    if (_serverFieldErrors.containsKey('description')) {
                      setState(
                        () => _serverFieldErrors = {..._serverFieldErrors}..remove('description'),
                      );
                    }
                  },
                ),
                const SizedBox(height: 28),
                PrimaryButton(
                  label: 'Save Task',
                  icon: Icons.save_outlined,
                  isLoading: isSubmitting,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
