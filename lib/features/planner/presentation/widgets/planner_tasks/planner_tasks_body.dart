import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_page_header.dart';
import '../../../../../core/widgets/app_selectable_filter_chip_row.dart';
import '../../../../../core/widgets/app_spaced_column.dart';
import '../../../domain/entities/planner_task_entity.dart';

class PlannerTasksBody extends StatelessWidget {
  const PlannerTasksBody(
      {super.key,
      required this.filters,
      this.onFilterChanged,
      this.selectedIndex = 0,
      required this.tasks,
      this.onTaskPressed});

  final List<String> filters;
  final ValueChanged<int>? onFilterChanged;
  final int selectedIndex;
  final List<PlannerTaskEntity> tasks;
  final ValueChanged<PlannerTaskEntity>? onTaskPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(
            title: LocaleKeys.plannerTasksTitle.tr(),
            subtitle: LocaleKeys.plannerTasksSubtitle.tr()),
        AppSelectableFilterChipRow(
            labels: filters,
            initialIndex: selectedIndex,
            onSelected: onFilterChanged),
        Gap.h20,
        Padding(
          padding: AppSpace.screenHorizontal,
          child: AppSpacedColumn(
            children: [
              for (final task in tasks)
                AppListRowCard(
                  icon: task.icon,
                  title: task.title,
                  subtitle: task.line,
                  onTap:
                      onTaskPressed == null ? null : () => onTaskPressed!(task),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
