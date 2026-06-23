import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/theme/app_theme.dart';
import 'domain/repositories/task_repository.dart';
import 'domain/usecases/create_task.dart';
import 'domain/usecases/get_task_detail.dart';
import 'domain/usecases/get_tasks.dart';
import 'domain/usecases/update_task_status.dart';
import 'presentation/cubit/task_list/task_list_cubit.dart';
import 'presentation/pages/task_list_page.dart';

/// Composition root.
///
/// [TaskRepository] is the only thing main.dart needs to construct by
/// hand (it needs the Dio client + SharedPreferences instance). Every
/// usecase below it is wired here via `RepositoryProvider.create`, which
/// is lazy - so even though all four usecases are "provided" up front,
/// none of them actually allocate anything until a page calls
/// `context.read<X>()` for the first time.
class TaskTrackerApp extends StatelessWidget {
  const TaskTrackerApp({super.key, required this.repository});

  final TaskRepository repository;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<TaskRepository>.value(value: repository),
        RepositoryProvider<GetTasks>(create: (ctx) => GetTasks(ctx.read())),
        RepositoryProvider<GetTaskDetail>(create: (ctx) => GetTaskDetail(ctx.read())),
        RepositoryProvider<CreateTask>(create: (ctx) => CreateTask(ctx.read())),
        RepositoryProvider<UpdateTaskStatus>(create: (ctx) => UpdateTaskStatus(ctx.read())),
      ],
      child: BlocProvider<TaskListCubit>(
        // App-level (not per-page) because TaskListPage is the root of
        // the navigation stack - its Cubit should live for the whole
        // session, not be recreated every time the user navigates back
        // to it from Add Task / Detail.
        create: (ctx) => TaskListCubit(
          getTasks: ctx.read<GetTasks>(),
          updateTaskStatus: ctx.read<UpdateTaskStatus>(),
        ),
        child: MaterialApp(
          title: 'Task Tracker',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          home: const TaskListPage(),
        ),
      ),
    );
  }
}
