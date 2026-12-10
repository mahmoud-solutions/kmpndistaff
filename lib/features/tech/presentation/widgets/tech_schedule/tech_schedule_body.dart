import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_page_header.dart';
import '../../../../../core/widgets/app_row_time_trailing.dart';
import '../../../../../core/widgets/app_selectable_filter_chip_row.dart';
import '../../../../../core/widgets/app_spaced_column.dart';
import '../../../domain/entities/tech_task_entity.dart';

class TechScheduleBody extends StatelessWidget {
  const TechScheduleBody({
    super.key,
    required this.shiftLine,
    required this.days,
    required this.tasks,
    this.onTaskPressed,
    this.onDaySelected,
    this.initialDayIndex = 0,
  });

  final String shiftLine;
  final List<String> days;
  final List<TechTaskEntity> tasks;
  final ValueChanged<TechTaskEntity>? onTaskPressed;
  final ValueChanged<int>? onDaySelected;
  final int initialDayIndex;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(
            title: LocaleKeys.techScheduleTitle.tr(), subtitle: shiftLine),
        AppSelectableFilterChipRow(
            labels: days,
            initialIndex: initialDayIndex,
            onSelected: onDaySelected),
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
                  trailing: AppRowTimeTrailing(time: task.time),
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
