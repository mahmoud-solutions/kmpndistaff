import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/helpers/call_contact.dart';
import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/network/storage_files.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_backend_action.dart';
import '../../../../core/widgets/app_info_line_data.dart';
import '../../../../core/widgets/app_load_view.dart';
import '../../../../core/widgets/app_messages.dart';
import '../../../../core/widgets/app_photo_viewer_screen.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_secondary_button.dart';
import '../../../auth/presentation/staff_compound.dart';
import '../../../shift/presentation/helpers/shift_time_formatting.dart';
import '../../../tech/domain/entities/tech_work_order_entity.dart';
import '../../../tech/presentation/backend/tech_backend_texts.dart';
import '../../domain/entities/planner_backend_entities.dart';
import '../../domain/usecases/assign_planner_technician.dart';
import '../../domain/usecases/get_assignable_technicians.dart';
import '../../domain/usecases/get_planner_task_detail.dart';
import '../../domain/usecases/schedule_planner_task.dart';
import '../cubit/planner_schedule_cubit.dart';
import '../planner_routes.dart';
import '../widgets/planner_task/planner_schedule_sheet_widget.dart';
import '../widgets/planner_task/planner_task_body.dart';
import '../widgets/planner_task/planner_technician_sheet_widget.dart';

class StaffPlannerTaskScreen extends StatelessWidget {
  const StaffPlannerTaskScreen({super.key, required this.taskId});

  final String taskId;

  static Future<PlannerAssignableTechnicianEntity?> _chooseTechnician(
    BuildContext context,
    List<PlannerAssignableTechnicianEntity> technicians,
  ) =>
      showAppFloatingSheet<PlannerAssignableTechnicianEntity>(
        context,
        builder: (sheetContext) => PlannerTechnicianSheetWidget(
          options: [
            for (final technician in technicians)
              PlannerTechnicianSheetOption(
                letter: firstLetter(technician.name),
                name: technician.name,
                line: LocaleKeys.plannerBackendTechnicianOption.tr(namedArgs: {
                  'trade': TechBackendTexts.trade(technician.trade),
                  'count': ltrIsolate('${technician.openTasks}'),
                  'shift': technician.isOnShift
                      ? LocaleKeys.plannerBackendOnShift.tr()
                      : LocaleKeys.plannerBackendOffShift.tr(),
                }),
              ),
          ],
          onSelected: (index) =>
              Navigator.pop(sheetContext, technicians[index]),
        ),
      );

  static Future<PlannerAppointment?> _chooseAppointment(
    BuildContext context,
    PlannerTaskDetailEntity detail,
  ) {
    final languageCode = context.locale.languageCode;
    return showAppFloatingSheet<PlannerAppointment>(
      context,
      builder: (sheetContext) => BlocProvider(
        create: (_) => PlannerScheduleCubit(
          initialDate: detail.preferredDate,
          initialWindow: detail.preferredWindow,
        ),
        child: BlocBuilder<PlannerScheduleCubit, PlannerScheduleState>(
          builder: (cubitContext, schedule) {
            final cubit = cubitContext.read<PlannerScheduleCubit>();
            return PlannerScheduleSheetWidget(
              dayLabels: [
                for (final day in cubit.days) dayAndDateOf(day, languageCode),
              ],
              windowLabels: [
                for (final window in PlannerScheduleCubit.windows)
                  TechBackendTexts.windowLabel(window),
              ],
              dayIndex: schedule.dayIndex,
              windowIndex: schedule.windowIndex,
              onDayChanged: cubit.selectDay,
              onWindowChanged: cubit.selectWindow,
              onSavePressed: () =>
                  Navigator.pop(sheetContext, cubit.appointment),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.plannerTaskTitle.tr());
    final languageCode = context.locale.languageCode;
    return AppLoadView<PlannerTaskDetailEntity>(
      load: () => serviceLocator<GetPlannerTaskDetail>()(taskId),
      backRow: backRow,
      builder: (context, detail, reload) => AppBackendAction(
        builder: (context, isBusy, send) {
          final trade = TechBackendTexts.trade(detail.trade);
          final place = detail.place ?? detail.unitName ?? '';
          final status =
              TechBackendTexts.status(WorkOrderStatus.fromCode(detail.status));
          final techName = detail.technicianName ??
              (detail.technicianProfileId != null
                  ? LocaleKeys.plannerBackendTechnicianNumber
                      .tr(namedArgs: {'id': '${detail.technicianProfileId}'})
                  : LocaleKeys.plannerBackendNoTechnicianAssigned.tr());
          final workingSince = detail.startedAt != null
              ? LocaleKeys.plannerTaskWorkingSince.tr(
                  namedArgs: {'time': formatClock(clockOf(detail.startedAt!))},
                )
              : status;
          final appointment = detail.preferredDate == null
              ? null
              : LocaleKeys.plannerBackendAppointmentValue.tr(namedArgs: {
                  'date': dayAndDateOf(detail.preferredDate!, languageCode),
                  'window': detail.preferredWindow == null
                      ? ''
                      : TechBackendTexts.windowLabel(detail.preferredWindow!),
                });
          final facts = <AppInfoLineData>[
            AppInfoLineData(
              icon: AppIcons.circleDot,
              label: LocaleKeys.plannerBackendStatus.tr(),
              value: status,
            ),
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
            if (appointment != null)
              AppInfoLineData(
                icon: AppIcons.calendar,
                label: LocaleKeys.plannerBackendVisitWindow.tr(),
                value: appointment,
              )
            else if (detail.visitWindow != null)
              AppInfoLineData(
                icon: AppIcons.calendar,
                label: LocaleKeys.plannerBackendVisitWindow.tr(),
                value: TechBackendTexts.windowLabel(detail.visitWindow!),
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

          Future<void> openDecision() async {
            await context.push(PlannerRoutes.decision(detail.id));
            await reload();
          }

          void assignTechnician() => send(
                () => StaffCompound.run((compoundId) =>
                    serviceLocator<GetAssignableTechnicians>()(compoundId)),
                onSuccess: (technicians) async {
                  final chosen = await _chooseTechnician(context, technicians);
                  if (chosen == null || !context.mounted) return;
                  await send(
                    () => serviceLocator<AssignPlannerTechnician>()(
                      AssignPlannerTechnicianParams(
                        orderId: detail.id,
                        technicianProfileId: chosen.profileId,
                        version: detail.version,
                      ),
                    ),
                    onSuccess: (_) {
                      context.showAppMessage(
                          LocaleKeys.plannerBackendTechnicianAssigned.tr());
                      reload();
                    },
                  );
                },
              );

          Future<void> changeAppointment() async {
            final chosen = await _chooseAppointment(context, detail);
            if (chosen == null || !context.mounted) return;
            await send(
              () => serviceLocator<SchedulePlannerTask>()(
                SchedulePlannerTaskParams(
                  orderId: detail.id,
                  date: chosen.date,
                  window: chosen.window,
                  version: detail.version,
                ),
              ),
              onSuccess: (_) {
                context.showAppMessage(
                    LocaleKeys.plannerBackendAppointmentSaved.tr());
                reload();
              },
            );
          }

          final actions = <(String, IconData, VoidCallback)>[
            if (needsDecision)
              (
                LocaleKeys.plannerBackendDecisionTitle.tr(),
                AppIcons.check,
                openDecision,
              ),
            if (detail.canAssign)
              (
                LocaleKeys.plannerBackendAssignTechnician.tr(),
                AppIcons.userCheck,
                assignTechnician,
              ),
            if (detail.canSchedule)
              (
                LocaleKeys.plannerBackendChangeAppointment.tr(),
                AppIcons.calendar,
                changeAppointment,
              ),
          ];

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
                  : () => callContact(context, detail.technicianPhone!),
              photosLabel: detail.photoPaths.isEmpty
                  ? null
                  : TechBackendTexts.photosLabel(detail.photoPaths.length),
              onPhotosPressed: () => openPhotoViewer(
                context,
                bucket: StorageFiles.maintenance,
                paths: detail.photoPaths,
              ),
            ),
            pinned: actions.isEmpty
                ? null
                : AppPinnedActions(
                    primary: AppPrimaryButton(
                      label: actions.first.$1,
                      icon: actions.first.$2,
                      isLoading: isBusy,
                      onPressed: actions.first.$3,
                    ),
                    secondary: actions.length < 2
                        ? null
                        : AppSecondaryButton(
                            label: actions[1].$1,
                            icon: actions[1].$2,
                            onPressed: isBusy ? null : actions[1].$3,
                          ),
                  ),
          );
        },
      ),
    );
  }
}
