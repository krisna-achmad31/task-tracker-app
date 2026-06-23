import 'package:flutter/material.dart';
import 'package:task_shared/task_shared.dart';

import '../../core/widgets/status_badge.dart';

/// One row in the Task List. Tapping the card opens the Detail page;
/// tapping the checkbox toggles status right from the list (optimistic
/// update handled by TaskListCubit) for the common "just mark it done"
/// case without a full navigation round trip.
class TaskListItem extends StatelessWidget {
  const TaskListItem({
    super.key,
    required this.task,
    required this.onTap,
    required this.onToggleStatus,
  });

  final Task task;
  final VoidCallback onTap;
  final VoidCallback onToggleStatus;

  @override
  Widget build(BuildContext context) {
    final isDone = task.status.isDone;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconButton(
                onPressed: onToggleStatus,
                icon: Icon(
                  isDone ? Icons.check_circle : Icons.radio_button_unchecked,
                  color: isDone ? Colors.green : Colors.grey.shade400,
                ),
                tooltip: isDone ? 'Mark as pending' : 'Mark as done',
                visualDensity: VisualDensity.compact,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            decoration: isDone ? TextDecoration.lineThrough : null,
                            color: isDone ? Colors.grey.shade500 : null,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      task.description,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey.shade600,
                          ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    StatusBadge(status: task.status, dense: true),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
