import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/planner_task_entity.dart';
import '../widgets/planner_due/planner_due_body.dart';

class PlannerDueScreen extends StatelessWidget {
  const PlannerDueScreen({super.key});

  List<(PlannerTaskEntity, String)> get _tasks => [
        (
          PlannerTaskEntity(
            id: 'ac',
            icon: AppIcons.snowflake,
            title: LocaleKeys.plannerSampleTask3.tr(),
            line: LocaleKeys.plannerSampleTask3Line.tr(),
          ),
          LocaleKeys.plannerDueMinutesLeft
              .tr(namedArgs: {'count': ltrIsolate('20')}),
        ),
        (
          PlannerTaskEntity(
            id: 'power-cut',
            icon: AppIcons.zap,
            title: LocaleKeys.plannerSampleKitchenPowerCut.tr(),
            line: LocaleKeys.plannerSampleTask2Line.tr(),
          ),
          LocaleKeys.plannerDueMinutesLeft
              .tr(namedArgs: {'count': ltrIsolate('35')}),
        ),
        (
          PlannerTaskEntity(
            id: 'drain',
            icon: AppIcons.wrench,
            title: LocaleKeys.plannerSampleTask4.tr(),
            line: LocaleKeys.plannerSampleTask4Line.tr(),
          ),
          LocaleKeys.plannerDueHourLeft.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.plannerDueTitle.tr()),
      body: PlannerDueBody(
        filters: [
          LocaleKeys.plannerDueAlmostLate.tr(),
          LocaleKeys.plannerDueLate.tr(),
          LocaleKeys.plannerDueOnTime.tr(),
        ],
        tasks: _tasks,
      ),
    );
  }
}
