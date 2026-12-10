import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_info_line_data.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../widgets/planner_task/planner_task_body.dart';

class PlannerTaskScreen extends StatelessWidget {
  const PlannerTaskScreen({super.key, required this.taskId});

  final String taskId;

  List<AppInfoLineData> get _facts => [
        AppInfoLineData(
          icon: AppIcons.mapPin,
          label: LocaleKeys.plannerTaskPlace.tr(),
          value: LocaleKeys.plannerSampleKitchenPlace.tr(),
        ),
        AppInfoLineData(
            icon: AppIcons.wrench,
            label: LocaleKeys.plannerTaskTrade.tr(),
            value: LocaleKeys.plannerSamplePlumbing.tr()),
        AppInfoLineData(
            icon: AppIcons.clock,
            label: LocaleKeys.plannerTaskCreated.tr(),
            value: formatClock('09:20')),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.plannerTaskTitle.tr()),
      body: PlannerTaskBody(
        workingSince: LocaleKeys.plannerTaskWorkingSince
            .tr(namedArgs: {'time': formatClock('10:04')}),
        title: LocaleKeys.plannerSampleTask1.tr(),
        description: LocaleKeys.plannerSampleKitchenLeakDescription.tr(),
        facts: _facts,
        technicianLetter: LocaleKeys.plannerSampleTamerLetter.tr(),
        technicianName: LocaleKeys.plannerSampleTamerName.tr(),
        technicianLine: LocaleKeys.plannerSamplePlumber.tr(),
      ),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.plannerTaskInternalHint.tr(),
        primary: AppPrimaryButton(
          label: LocaleKeys.plannerTaskAddNote.tr(),
          icon: AppIcons.messageSquarePlus,
          onPressed: () {},
        ),
      ),
    );
  }
}
