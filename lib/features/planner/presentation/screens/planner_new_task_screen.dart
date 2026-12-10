import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../widgets/planner_new_task/planner_new_task_body.dart';

class PlannerNewTaskScreen extends StatelessWidget {
  const PlannerNewTaskScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.plannerNewTaskTitle.tr()),
      body: PlannerNewTaskBody(
        trades: [
          LocaleKeys.plannerNewTaskPlumbing.tr(),
          LocaleKeys.plannerNewTaskElectricity.tr(),
          LocaleKeys.plannerNewTaskAc.tr(),
          LocaleKeys.plannerNewTaskCleaning.tr(),
        ],
        initialTradeIndex: 1,
        initialPlace: LocaleKeys.plannerSampleFloor4.tr(),
      ),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.plannerSampleNewTaskHint.tr(),
        primary: AppPrimaryButton(
          label: LocaleKeys.plannerNewTaskCreate.tr(),
          icon: AppIcons.plus,
          onPressed: () => context.pop(),
        ),
      ),
    );
  }
}
