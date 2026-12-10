import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/planner_task_entity.dart';
import '../planner_routes.dart';
import '../widgets/planner_tasks/planner_tasks_body.dart';

class PlannerTasksScreen extends StatelessWidget {
  const PlannerTasksScreen({super.key});

  List<String> get _filters => [
        LocaleKeys.plannerTasksFilterInProgress.tr(),
        LocaleKeys.plannerTasksFilterWaitingPart.tr(),
        LocaleKeys.plannerTasksFilterNotSolved.tr(),
        LocaleKeys.plannerTasksFilterNoTechnician.tr(),
        LocaleKeys.plannerTasksFilterDone.tr(),
      ];

  List<PlannerTaskEntity> get _tasks => [
        PlannerTaskEntity(
          id: 'kitchen-leak',
          icon: AppIcons.wrench,
          title: LocaleKeys.plannerSampleTask1.tr(),
          line: LocaleKeys.plannerSampleTask1Line.tr(),
        ),
        PlannerTaskEntity(
          id: 'power-cut',
          icon: AppIcons.zap,
          title: LocaleKeys.plannerSampleTask2.tr(),
          line: LocaleKeys.plannerSampleTask2Line.tr(),
        ),
        PlannerTaskEntity(
          id: 'ac',
          icon: AppIcons.snowflake,
          title: LocaleKeys.plannerSampleTask3.tr(),
          line: LocaleKeys.plannerSampleTask3Line.tr(),
        ),
        PlannerTaskEntity(
          id: 'drain',
          icon: AppIcons.wrench,
          title: LocaleKeys.plannerSampleTask4.tr(),
          line: LocaleKeys.plannerSampleTask4Line.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      hasTabBar: true,
      body: PlannerTasksBody(
        filters: _filters,
        tasks: _tasks,
        onTaskPressed: (task) => context.push(PlannerRoutes.task(task.id)),
      ),
    );
  }
}
