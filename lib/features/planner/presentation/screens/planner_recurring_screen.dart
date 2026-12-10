import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/planner_task_entity.dart';
import '../widgets/planner_recurring/planner_recurring_body.dart';

class PlannerRecurringScreen extends StatelessWidget {
  const PlannerRecurringScreen({super.key});

  List<PlannerTaskEntity> get _items => [
        PlannerTaskEntity(
            id: 'pool',
            icon: AppIcons.waves,
            title: LocaleKeys.plannerSampleR1.tr(),
            line: LocaleKeys.plannerSampleR1Line.tr()),
        PlannerTaskEntity(
            id: 'filters',
            icon: AppIcons.snowflake,
            title: LocaleKeys.plannerSampleR2.tr(),
            line: LocaleKeys.plannerSampleR2Line.tr()),
        PlannerTaskEntity(
            id: 'generator',
            icon: AppIcons.zap,
            title: LocaleKeys.plannerSampleR3.tr(),
            line: LocaleKeys.plannerSampleR3Line.tr()),
        PlannerTaskEntity(
            id: 'tanks',
            icon: AppIcons.droplets,
            title: LocaleKeys.plannerSampleR4.tr(),
            line: LocaleKeys.plannerSampleR4Line.tr()),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.plannerRecurringTitle.tr()),
      body: PlannerRecurringBody(items: _items),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.plannerRecurringHint.tr(),
        primary: AppPrimaryButton(
            label: LocaleKeys.plannerRecurringAdd.tr(),
            icon: AppIcons.plus,
            onPressed: () {}),
      ),
    );
  }
}
