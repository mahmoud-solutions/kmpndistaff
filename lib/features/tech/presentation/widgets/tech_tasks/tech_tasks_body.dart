import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_action_card.dart';
import '../../../../../core/widgets/app_section_header.dart';
import '../../../../../core/widgets/app_shortcut_chip.dart';
import '../../../domain/entities/tech_task_entity.dart';
import 'tech_tasks_later_list_widget.dart';
import 'tech_tasks_top_sheet_widget.dart';

class TechTasksBody extends StatelessWidget {
  const TechTasksBody({
    super.key,
    required this.staffName,
    required this.postLine,
    required this.todayCount,
    required this.doneCount,
    this.currentTask,
    required this.laterTasks,
    this.onAvailabilityPressed,
    this.onTaskPressed,
    this.onTodayLongPressed,
    this.onDoneLongPressed,
    this.onReportFaultPressed,
  });

  final String staffName;
  final String postLine;
  final int todayCount;
  final int doneCount;

  /// Hidden when there is no task to do now.
  final TechTaskEntity? currentTask;
  final List<TechTaskEntity> laterTasks;
  final VoidCallback? onAvailabilityPressed;
  final ValueChanged<TechTaskEntity>? onTaskPressed;
  final VoidCallback? onTodayLongPressed;
  final VoidCallback? onDoneLongPressed;
  final VoidCallback? onReportFaultPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TechTasksTopSheetWidget(
          staffName: staffName,
          postLine: postLine,
          todayCount: todayCount,
          doneCount: doneCount,
          onAvailabilityPressed: onAvailabilityPressed,
          onTodayLongPressed: onTodayLongPressed,
          onDoneLongPressed: onDoneLongPressed,
        ),
        Padding(
          padding: AppSpace.screenHorizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (currentTask case final task?) ...[
                AppSectionHeader(title: LocaleKeys.techHomeCurrentTask.tr()),
                AppActionCard(
                  chipIcon: AppIcons.footprints,
                  chipLabel: task.time,
                  title: task.title,
                  line: task.line,
                  buttonLabel: LocaleKeys.techHomeOpenTask.tr(),
                  onPressed:
                      onTaskPressed == null ? null : () => onTaskPressed!(task),
                ),
              ],
              AppSectionHeader(title: LocaleKeys.techHomeRestOfDay.tr()),
              TechTasksLaterListWidget(
                  tasks: laterTasks, onTaskPressed: onTaskPressed),
              Gap.h12,
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: AppShortcutChip(
                  icon: AppIcons.triangleAlert,
                  label: LocaleKeys.techFaultTitle.tr(),
                  onTap: onReportFaultPressed,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
