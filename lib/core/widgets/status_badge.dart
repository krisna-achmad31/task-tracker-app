import 'package:flutter/material.dart';
import 'package:task_shared/task_shared.dart';

import '../theme/app_theme.dart';

/// Small pill showing a [TaskStatus]. The single place that decides what
/// color/icon "Done" vs "Pending" map to - List items and the Detail page
/// both use this instead of duplicating the color logic.
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status, this.dense = false});

  final TaskStatus status;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final isDone = status.isDone;
    final color = isDone ? AppTheme.doneColor : AppTheme.pendingColor;
    final background = isDone ? AppTheme.doneBackground : AppTheme.pendingBackground;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: dense ? 8 : 12, vertical: dense ? 4 : 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isDone ? Icons.check_circle : Icons.radio_button_unchecked,
            size: dense ? 14 : 16,
            color: color,
          ),
          SizedBox(width: dense ? 4 : 6),
          Text(
            status.label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: dense ? 12 : 13,
            ),
          ),
        ],
      ),
    );
  }
}
