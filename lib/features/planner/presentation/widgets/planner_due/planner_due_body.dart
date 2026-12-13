import 'package:flutter/widgets.dart';

import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_selectable_filter_chip_row.dart';
import '../../../../../core/widgets/app_spaced_column.dart';
import '../../../domain/entities/planner_task_entity.dart';
import 'planner_due_row_widget.dart';

class PlannerDueBody extends StatelessWidget {
  const PlannerDueBody(
      {super.key,
      required this.filters,
      required this.tasks,
      this.selectedIndex = 0,
      this.onFilterSelected,
      this.onTaskPressed});

  final List<String> filters;
  final List<(PlannerTaskEntity, String)> tasks;
  final int selectedIndex;
  final ValueChanged<int>? onFilterSelected;
  final ValueChanged<PlannerTaskEntity>? onTaskPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSelectableFilterChipRow(
            labels: filters,
            initialIndex: selectedIndex,
            onSelected: onFilterSelected),
        Gap.h20,
        Padding(
          padding: AppSpace.screenHorizontal,
          child: AppSpacedColumn(
            children: [
              for (final (task, timeLeft) in tasks)
                PlannerDueRowWidget(
                  task: task,
                  timeLeft: timeLeft,
                  onPressed: onTaskPressed == null
                      ? null
                      : () => onTaskPressed!(task),
                )
            ],
          ),
        ),
      ],
    );
  }
}
