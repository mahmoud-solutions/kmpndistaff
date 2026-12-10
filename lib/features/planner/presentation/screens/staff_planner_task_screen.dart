import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_info_line_data.dart';
import '../../../../core/widgets/app_load_view.dart';
import '../../../../core/widgets/app_messages.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../shift/presentation/helpers/shift_time_formatting.dart';
import '../../../tech/presentation/backend/tech_backend_texts.dart';
import '../../domain/entities/planner_backend_entities.dart';
import '../../domain/usecases/get_planner_task_detail.dart';
import '../planner_routes.dart';
import '../widgets/planner_task/planner_task_body.dart';

class StaffPlannerTaskScreen extends StatelessWidget {
  const StaffPlannerTaskScreen({super.key, required this.taskId});

  final String taskId;

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.plannerTaskTitle.tr());
    return AppLoadView<PlannerTaskDetailEntity>(
      load: () => serviceLocator<GetPlannerTaskDetail>()(taskId),
      backRow: backRow,
      builder: (context, detail, reload) {
        final trade = TechBackendTexts.trade(detail.trade);
        final place = detail.place ?? detail.unitName ?? '';
        final techName = detail.technicianName ??
            (detail.technicianProfileId != null
                ? LocaleKeys.plannerBackendTechnicianNumber
                    .tr(namedArgs: {'id': '${detail.technicianProfileId}'})
                : LocaleKeys.plannerBackendNoTechnicianAssigned.tr());
        final workingSince = detail.startedAt != null
            ? LocaleKeys.plannerTaskWorkingSince.tr(
                namedArgs: {
                  'time': formatClock(clockOf(detail.startedAt!)),
                },
              )
            : detail.status;
        final facts = <AppInfoLineData>[
          if (place.isNotEmpty)
            AppInfoLineData(
              icon: AppIcons.mapPin,
              label: LocaleKeys.plannerTaskPlace.tr(),
              value: place,
            ),
          AppInfoLineData(
            icon: AppIcons.wrench,
            label: LocaleKeys.plannerTaskTrade.tr(),
            value: trade,
          ),
          if (detail.visitWindow != null)
            AppInfoLineData(
              icon: AppIcons.calendar,
              label: LocaleKeys.plannerBackendVisitWindow.tr(),
              value: detail.visitWindow!,
            ),
          if (detail.createdAt != null)
            AppInfoLineData(
              icon: AppIcons.clock,
              label: LocaleKeys.plannerTaskCreated.tr(),
              value: formatClock(clockOf(detail.createdAt!)),
            ),
        ];
        final needsDecision = detail.status == 'not_solved' ||
            detail.status == 'contractor' ||
            detail.status == 'with_contractor';
        return AppScaffold(
          backRow: backRow,
          body: PlannerTaskBody(
            workingSince: workingSince,
            title: detail.title ?? trade,
            description: detail.description ?? detail.note ?? '',
            facts: facts,
            technicianLetter: firstLetter(techName),
            technicianName: techName,
            technicianLine: [
              TechBackendTexts.trade(detail.technicianTrade ?? detail.trade),
              if (detail.technicianPhone != null)
                ltrIsolate(detail.technicianPhone!),
            ].join(' · '),
            onCallPressed: detail.technicianPhone == null
                ? null
                : () => context.showAppMessage(detail.technicianPhone!),
          ),
          pinned: needsDecision
              ? AppPinnedActions(
                  primary: AppPrimaryButton(
                    label: LocaleKeys.plannerBackendDecisionTitle.tr(),
                    icon: AppIcons.check,
                    onPressed: () async {
                      await context.push(PlannerRoutes.decision(detail.id));
                      reload();
                    },
                  ),
                )
              : null,
        );
      },
    );
  }
}
