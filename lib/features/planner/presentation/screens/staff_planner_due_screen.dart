import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/presentation/selection_cubit.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_load_view.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_status_body.dart';
import '../../../auth/presentation/staff_compound.dart';
import '../../../tech/presentation/backend/tech_backend_texts.dart';
import '../../domain/entities/planner_backend_entities.dart';
import '../../domain/entities/planner_task_entity.dart';
import '../../domain/usecases/get_planner_due_tasks.dart';
import '../planner_routes.dart';
import '../widgets/planner_due/planner_due_body.dart';

class StaffPlannerDueScreen extends StatelessWidget {
  const StaffPlannerDueScreen({super.key});

  static const int _almostLateMinutes = 60;

  static int _groupOf(PlannerDueRowEntity row) {
    if (row.minutesLeft < 0) return 1;
    if (row.minutesLeft <= _almostLateMinutes) return 0;
    return 2;
  }

  static String _timeLabel(int minutes) {
    final late = minutes < 0;
    final value = minutes.abs();
    if (value >= 120) {
      final hours = ltrIsolate('${value ~/ 60}');
      return late
          ? LocaleKeys.plannerDueHoursLate.tr(namedArgs: {'count': hours})
          : LocaleKeys.plannerDueHoursLeft.tr(namedArgs: {'count': hours});
    }
    if (!late && value >= 60) return LocaleKeys.plannerDueHourLeft.tr();
    final count = ltrIsolate('$value');
    return late
        ? LocaleKeys.plannerDueMinutesLate.tr(namedArgs: {'count': count})
        : LocaleKeys.plannerDueMinutesLeft.tr(namedArgs: {'count': count});
  }

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.plannerDueTitle.tr());
    return AppLoadView<List<PlannerDueRowEntity>>(
      load: () => StaffCompound.run(
          (compoundId) => serviceLocator<GetPlannerDueTasks>()(compoundId)),
      backRow: backRow,
      refreshEvery: const Duration(minutes: 1),
      builder: (context, rows, reload) => BlocProvider(
        create: (_) => SelectionCubit(),
        child: BlocBuilder<SelectionCubit, int>(
          builder: (context, groupIndex) {
            final shown = [
              for (final row in rows)
                if (_groupOf(row) == groupIndex) row,
            ];
            int countOf(int group) =>
                rows.where((row) => _groupOf(row) == group).length;
            return AppScaffold(
              backRow: backRow,
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PlannerDueBody(
                    selectedIndex: groupIndex,
                    onFilterSelected: context.read<SelectionCubit>().select,
                    filters: [
                      for (final (index, key) in [
                        LocaleKeys.plannerDueAlmostLate,
                        LocaleKeys.plannerDueLate,
                        LocaleKeys.plannerDueOnTime,
                      ].indexed)
                        '${key.tr()} ${ltrIsolate('${countOf(index)}')}',
                    ],
                    tasks: [
                      for (final row in shown)
                        (
                          PlannerTaskEntity(
                            id: row.id,
                            icon: row.isUrgent
                                ? AppIcons.triangleAlert
                                : AppIcons.wrench,
                            title:
                                row.title ?? TechBackendTexts.trade(row.trade),
                            line: [
                              row.unitName ?? row.place,
                              row.technicianName ??
                                  LocaleKeys.plannerTasksNoTechnician.tr(),
                            ].whereType<String>().join(' · '),
                          ),
                          _timeLabel(row.minutesLeft),
                        ),
                    ],
                    onTaskPressed: (task) =>
                        context.push(PlannerRoutes.task(task.id)),
                  ),
                  if (shown.isEmpty)
                    AppStatusBody.message(
                      icon: AppIcons.clock,
                      title: LocaleKeys.plannerDueEmpty.tr(),
                      line: '',
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
