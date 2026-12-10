import 'package:flutter/widgets.dart';

import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_row_time_trailing.dart';
import '../../../../../core/widgets/app_spaced_column.dart';
import '../../../domain/entities/tech_task_entity.dart';

class TechTasksLaterListWidget extends StatelessWidget {
  const TechTasksLaterListWidget(
      {super.key, required this.tasks, this.onTaskPressed});

  final List<TechTaskEntity> tasks;
  final ValueChanged<TechTaskEntity>? onTaskPressed;

  @override
  Widget build(BuildContext context) {
    return AppSpacedColumn(
      children: [
        for (final task in tasks)
          AppListRowCard(
            icon: task.icon,
            title: task.title,
            subtitle: task.line,
            trailing: AppRowTimeTrailing(time: task.time),
            onTap: onTaskPressed == null ? null : () => onTaskPressed!(task),
          ),
      ],
    );
  }
}
