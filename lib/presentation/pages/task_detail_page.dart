import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:task_shared/task_shared.dart';

import '../../core/network/app_exceptions.dart';
import '../../core/widgets/error_state_view.dart';
import '../../core/widgets/loading_view.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/status_badge.dart';
import '../../domain/usecases/get_task_detail.dart';
import '../../domain/usecases/update_task_status.dart';
import '../cubit/task_detail/task_detail_cubit.dart';
import '../cubit/task_detail/task_detail_state.dart';

class TaskDetailPage extends StatelessWidget {
  const TaskDetailPage({super.key, required this.initialTask});

  final Task initialTask;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => TaskDetailCubit(
        getTaskDetail: context.read<GetTaskDetail>(),
        updateTaskStatus: context.read<UpdateTaskStatus>(),
        initialTask: initialTask,
      )..loadTask(initialTask.id),
      child: const _TaskDetailView(),
    );
  }
}

class _TaskDetailView extends StatelessWidget {
  const _TaskDetailView();

  Future<void> _toggleStatus(BuildContext context) async {
    try {
      await context.read<TaskDetailCubit>().toggleStatus();
    } catch (error) {
      if (!context.mounted) return;
      final message = error is AppException ? error.message : 'Failed to update task status.';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Task Detail')),
      body: BlocBuilder<TaskDetailCubit, TaskDetailState>(
        builder: (context, state) {
          final task = state.task;

          if (task == null) {
            if (state.status == TaskDetailStatus.failure) {
              return ErrorStateView(
                message: state.errorMessage ?? 'Something went wrong.',
                onRetry: () => context.read<TaskDetailCubit>().loadTask(state.task?.id ?? ''),
              );
            }
            return const LoadingView(message: 'Loading task...');
          }

          final dateFormat = DateFormat('dd MMM yyyy, HH:mm');

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StatusBadge(status: task.status),
                const SizedBox(height: 16),
                Text(task.title, style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 16),
                Text(
                  'Description',
                  style: Theme.of(context)
                      .textTheme
                      .labelLarge
                      ?.copyWith(color: Colors.grey.shade600),
                ),
                const SizedBox(height: 6),
                Text(task.description, style: Theme.of(context).textTheme.bodyLarge),
                const SizedBox(height: 24),
                _MetaRow(label: 'Created', value: dateFormat.format(task.createdAt.toLocal())),
                const SizedBox(height: 6),
                _MetaRow(label: 'Last updated', value: dateFormat.format(task.updatedAt.toLocal())),
                const SizedBox(height: 32),
                PrimaryButton(
                  label: task.status.isDone ? 'Mark as Pending' : 'Mark as Done',
                  icon: task.status.isDone ? Icons.undo : Icons.check_circle_outline,
                  isLoading: state.isUpdatingStatus,
                  onPressed: () => _toggleStatus(context),
                ),

              ],
            ),
          );
        },
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 110,
          child: Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
        ),
        Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
      ],
    );
  }
}
