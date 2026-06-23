import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_shared/task_shared.dart';

import '../../core/network/app_exceptions.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../core/widgets/error_state_view.dart';
import '../../core/widgets/loading_view.dart';
import '../../core/widgets/offline_banner.dart';
import '../cubit/task_list/task_list_cubit.dart';
import '../cubit/task_list/task_list_state.dart';
import '../widgets/task_list_item.dart';
import 'add_task_page.dart';
import 'task_detail_page.dart';

class TaskListPage extends StatefulWidget {
  const TaskListPage({super.key});

  @override
  State<TaskListPage> createState() => _TaskListPageState();
}

class _TaskListPageState extends State<TaskListPage> {
  @override
  void initState() {
    super.initState();
    context.read<TaskListCubit>().fetchTasks();
  }

  Future<void> _openAddTask() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const AddTaskPage()),
    );
    if (created == true && mounted) {
      await context.read<TaskListCubit>().refresh();
    }
  }

  Future<void> _openDetail(Task task) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => TaskDetailPage(initialTask: task)),
    );
    // Always refresh on return - simpler and more robust than threading a
    // "did it change" result back through every possible exit path
    // (back button, system back gesture, etc.), at the cost of one extra
    // GET /tasks call. A reasonable trade-off at this app's scale; see
    // README "Keputusan Teknikal" for the alternative considered.
    if (mounted) {
      await context.read<TaskListCubit>().refresh();
    }
  }

  Future<void> _toggleStatus(Task task) async {
    try {
      await context.read<TaskListCubit>().toggleStatus(task);
    } catch (error) {
      if (!mounted) return;
      final message = error is AppException ? error.message : 'Failed to update task status.';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Task Tracker')),
      body: BlocBuilder<TaskListCubit, TaskListState>(
        builder: (context, state) {
          switch (state.status) {
            case TaskListStatus.initial:
            case TaskListStatus.loading:
              return const LoadingView(message: 'Loading tasks...');

            case TaskListStatus.failure:
              return ErrorStateView(
                message: state.errorMessage ?? 'Something went wrong.',
                onRetry: () => context.read<TaskListCubit>().fetchTasks(),
              );

            case TaskListStatus.success:
              if (state.isEmpty) {
                return EmptyStateView(
                  message: 'No tasks yet.\nTap the + button to add your first task.',
                  icon: Icons.task_alt_outlined,
                  actionLabel: 'Add task',
                  onAction: _openAddTask,
                );
              }

              return Column(
                children: [
                  if (state.isOffline)
                    const OfflineBanner(
                      message: "You're offline. Showing previously loaded tasks.",
                    ),
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: () => context.read<TaskListCubit>().refresh(),
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                        itemCount: state.tasks.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final task = state.tasks[index];
                          return TaskListItem(
                            task: task,
                            onTap: () => _openDetail(task),
                            onToggleStatus: () => _toggleStatus(task),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              );
          }
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddTask,
        tooltip: 'Add task',
        child: const Icon(Icons.add),
      ),
    );
  }
}
