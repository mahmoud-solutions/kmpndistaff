import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' hide State;
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/location/location_choice.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/presentation/selection_cubit.dart';
import '../../../../core/result/result.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_backend_action.dart';
import '../../../../core/widgets/app_choice_data.dart';
import '../../../../core/widgets/app_info_line_data.dart';
import '../../../../core/widgets/app_load_view.dart';
import '../../../../core/widgets/app_messages.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_status_body.dart';
import '../../../../core/widgets/app_surface_scope.dart';
import '../../../auth/presentation/staff_compound.dart';
import '../../../notifications/domain/usecases/get_unread_notification_count.dart';
import '../../../shift/presentation/helpers/shift_time_formatting.dart';
import '../../../tech/presentation/backend/tech_backend_texts.dart';
import '../../domain/entities/planner_backend_entities.dart';
import '../../domain/entities/planner_task_entity.dart';
import '../../domain/entities/planner_technician_entity.dart';
import '../../domain/usecases/assign_planner_contractor.dart';
import '../../domain/usecases/close_planner_order.dart';
import '../../domain/usecases/complete_planner_contractor.dart';
import '../../domain/usecases/create_planned_task.dart';
import '../../domain/usecases/get_planner_summary.dart';
import '../../domain/usecases/get_planner_task_detail.dart';
import '../../domain/usecases/get_planner_tasks.dart';
import '../../domain/usecases/get_recurring_tasks.dart';
import '../../domain/usecases/set_recurring_task_active.dart';
import '../../domain/usecases/get_technicians_on_shift.dart';
import '../../domain/usecases/send_another_technician.dart';
import '../cubit/planner_decision_cubit.dart';
import '../cubit/planner_new_task_cubit.dart';
import '../planner_routes.dart';
import '../widgets/planner_decision/planner_decision_details_widget.dart';
import '../widgets/planner_decision/planner_decision_body.dart';
import '../widgets/planner_home/planner_home_body.dart';
import '../widgets/planner_new_task/planner_new_task_body.dart';
import '../widgets/planner_recurring/planner_recurring_body.dart';
import '../widgets/planner_tasks/planner_tasks_body.dart';
import '../widgets/planner_technicians/planner_technicians_body.dart';

typedef _PlannerHomeData = ({PlannerSummaryEntity summary, int unread});

class StaffPlannerHomeScreen extends StatelessWidget {
  const StaffPlannerHomeScreen({super.key});

  static ResultFuture<_PlannerHomeData> _load() async {
    final summaryFuture = StaffCompound.run(
        (compoundId) => serviceLocator<GetPlannerSummary>()(compoundId));
    final unreadFuture =
        serviceLocator<GetUnreadNotificationCount>()(const NoParams());
    final summary = await summaryFuture;
    final unread = await unreadFuture;
    return summary.map((value) =>
        (summary: value, unread: unread.getOrElse((_) => 0)));
  }

  @override
  Widget build(BuildContext context) {
    return AppLoadView<_PlannerHomeData>(
      load: _load,
      surface: AppSurface.dark,
      hasTabBar: true,
      refreshEvery: const Duration(minutes: 1),
      builder: (context, data, reload) {
        final summary = data.summary;
        final decisions = summary.decisionOrderIds;
        Future<void> openAndReload(String location) async {
          await context.push(location);
          await reload();
        }

        return AppScaffold(
          surface: AppSurface.dark,
          hasTabBar: true,
          extendsBehindStatusBar: true,
          body: PlannerHomeBody(
            staffName: StaffCompound.nameOr(
              LocaleKeys.rolesPlannerTitle.tr(),
              languageCode: context.locale.languageCode,
            ),
            roleLine: LocaleKeys.commonRoleLine.tr(namedArgs: {
              'role': LocaleKeys.rolesPlannerTitle.tr(),
              'post': LocaleKeys.rolesPlannerPost.tr(),
            }),
            inProgressCount: summary.inProgressCount,
            waitingPartCount: summary.waitingForPartCount,
            decisionTitle: LocaleKeys.plannerBackendDecisionsTitle
                .tr(namedArgs: {'count': ltrIsolate('${decisions.length}')}),
            decisionLine: decisions.isEmpty
                ? LocaleKeys.plannerBackendNoDecisions.tr()
                : LocaleKeys.plannerBackendDecisionsLine.tr(),
            hasUnreadNotifications: data.unread > 0,
            onNotificationsPressed: () =>
                openAndReload(PlannerRoutes.notifications),
            onInProgressPressed: () =>
                context.go(PlannerRoutes.tasksFiltered(0)),
            onWaitingPartPressed: () =>
                context.go(PlannerRoutes.tasksFiltered(1)),
            onDecidePressed: decisions.isEmpty
                ? null
                : () => openAndReload(PlannerRoutes.decision(decisions.first)),
            onNewTaskPressed: () => openAndReload(PlannerRoutes.newTask),
          ),
        );
      },
    );
  }
}

typedef _PlannerTaskLists = Map<PlannerTasksFilter, List<PlannerTaskRowEntity>>;

class StaffPlannerTasksScreen extends StatelessWidget {
  const StaffPlannerTasksScreen({super.key, this.initialFilterIndex = 0});

  final int initialFilterIndex;

  static const List<String> _filterKeys = [
    LocaleKeys.plannerTasksFilterInProgress,
    LocaleKeys.plannerTasksFilterWaitingPart,
    LocaleKeys.plannerTasksFilterNotSolved,
    LocaleKeys.plannerTasksFilterNoTechnician,
    LocaleKeys.plannerTasksFilterDone,
  ];

  static ResultFuture<_PlannerTaskLists> _loadAll() =>
      StaffCompound.run((compoundId) async {
        final results = await Future.wait([
          for (final filter in PlannerTasksFilter.values)
            serviceLocator<GetPlannerTasks>()(
                GetPlannerTasksParams(compoundId: compoundId, filter: filter)),
        ]);
        final lists = <PlannerTasksFilter, List<PlannerTaskRowEntity>>{};
        for (var i = 0; i < results.length; i++) {
          final failure = results[i].getLeft().toNullable();
          if (failure != null) return Left(failure);
          lists[PlannerTasksFilter.values[i]] =
              results[i].getOrElse((_) => const []);
        }
        return Right(lists);
      });

  static PlannerTaskEntity taskOf(PlannerTaskRowEntity row) => PlannerTaskEntity(
        id: row.id,
        icon: row.isUrgent ? AppIcons.triangleAlert : AppIcons.wrench,
        title: row.title ?? TechBackendTexts.trade(row.trade),
        line: [
          row.unitName ?? row.place,
          row.technicianName ?? LocaleKeys.plannerTasksNoTechnician.tr(),
          if (row.isUrgent) LocaleKeys.plannerTasksUrgent.tr(),
        ].whereType<String>().join(' · '),
      );

  @override
  Widget build(BuildContext context) {
    return AppLoadView<_PlannerTaskLists>(
      load: _loadAll,
      hasTabBar: true,
      refreshEvery: const Duration(minutes: 1),
      builder: (context, lists, reload) => BlocProvider(
        create: (_) => SelectionCubit(
            initialFilterIndex.clamp(0, PlannerTasksFilter.values.length - 1)),
        child: BlocBuilder<SelectionCubit, int>(
          builder: (context, filterIndex) {
            final rows = lists[PlannerTasksFilter.values[filterIndex]] ??
                const <PlannerTaskRowEntity>[];
            return AppScaffold(
              hasTabBar: true,
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PlannerTasksBody(
                    selectedIndex: filterIndex,
                    filters: [
                      for (var i = 0; i < _filterKeys.length; i++)
                        LocaleKeys.plannerTasksFilterCount.tr(namedArgs: {
                          'label': _filterKeys[i].tr(),
                          'count': ltrIsolate(
                              '${(lists[PlannerTasksFilter.values[i]] ?? const []).length}'),
                        }),
                    ],
                    onFilterChanged: context.read<SelectionCubit>().select,
                    tasks: [for (final row in rows) taskOf(row)],
                    onTaskPressed: (task) async {
                      await context.push(PlannerRoutes.task(task.id));
                      await reload();
                    },
                  ),
                  if (rows.isEmpty)
                    AppStatusBody.message(
                      icon: AppIcons.clipboardCheck,
                      title: LocaleKeys.plannerTasksEmpty.tr(),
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

/// «الفنيين» with a backend: `technicians_on_shift` and `planner_staff`.
class StaffPlannerTechniciansScreen extends StatelessWidget {
  const StaffPlannerTechniciansScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppLoadView<List<PlannerTechnicianRowEntity>>(
      load: () => StaffCompound.run(
          (compoundId) => serviceLocator<GetTechniciansOnShift>()(compoundId)),
      hasTabBar: true,
      refreshEvery: const Duration(minutes: 1),
      builder: (context, technicians, reload) => AppScaffold(
        hasTabBar: true,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PlannerTechniciansBody(
          filters: [LocaleKeys.plannerBackendAllTechnicians.tr()],
          technicians: [
            for (final technician in technicians)
              () {
                final name = technician.name ??
                    LocaleKeys.plannerBackendTechnicianNumber
                        .tr(namedArgs: {'id': '${technician.profileId}'});
                return PlannerTechnicianEntity(
                  letter: firstLetter(name),
                  name: name,
                  line: LocaleKeys.plannerBackendTechnicianLine.tr(namedArgs: {
                    'trade': TechBackendTexts.trade(technician.trade),
                    'count': '${technician.openTasks}',
                  }),
                  statusIcon: switch (technician.status) {
                    'break' => AppIcons.coffee,
                    'outside' => AppIcons.mapPin,
                    _ => AppIcons.circleCheck,
                  },
                  statusLabel: switch (technician.status) {
                    'break' => LocaleKeys.plannerTechniciansOnBreak.tr(),
                    'outside' => LocaleKeys.plannerTechniciansOutside.tr(),
                    _ => LocaleKeys.plannerTechniciansAvailable.tr(),
                  },
                );
              }(),
          ],
        ),
            if (technicians.isEmpty)
              AppStatusBody.message(
                icon: AppIcons.users,
                title: LocaleKeys.plannerTechniciansEmpty.tr(),
                line: '',
              ),
          ],
        ),
      ),
    );
  }
}

class StaffPlannerNewTaskScreen extends StatelessWidget {
  const StaffPlannerNewTaskScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PlannerNewTaskCubit(),
      child: BlocBuilder<PlannerNewTaskCubit, PlannerNewTaskState>(
        builder: (context, form) {
          final cubit = context.read<PlannerNewTaskCubit>();
          return AppBackendAction(
            builder: (context, isBusy, send) => AppScaffold(
              backRow: AppBackRow(title: LocaleKeys.plannerNewTaskTitle.tr()),
              body: PlannerNewTaskBody(
                trades: [
                  LocaleKeys.plannerNewTaskPlumbing.tr(),
                  LocaleKeys.plannerNewTaskElectricity.tr(),
                  LocaleKeys.plannerNewTaskAc.tr(),
                  LocaleKeys.plannerNewTaskCleaning.tr(),
                ],
                initialTradeIndex: form.tradeIndex,
                initialPlace: '',
                onTradeChanged: cubit.selectTrade,
                onUrgentChanged: cubit.setUrgent,
                placeController: cubit.placeController,
                onPlacePressed: () async {
                  final picked =
                      await chooseLocation(context, initial: form.location);
                  if (picked != null) cubit.setLocation(picked);
                },
                descriptionController: cubit.descriptionController,
              ),
              pinned: AppPinnedActions(
                primary: AppPrimaryButton(
                  label: LocaleKeys.plannerNewTaskCreate.tr(),
                  icon: AppIcons.plus,
                  isLoading: isBusy,
                  onPressed: () {
                    if (!cubit.isFilled) {
                      context.showAppMessage(LocaleKeys
                          .plannerBackendFillPlaceAndDescription
                          .tr());
                      return;
                    }
                    send(
                      () => StaffCompound.run(
                        (compoundId) => serviceLocator<CreatePlannedTask>()(
                          CreatePlannedTaskParams(
                            compoundId: compoundId,
                            trade: cubit.tradeCode,
                            place: cubit.placeController.text,
                            description: cubit.descriptionController.text,
                            urgent: form.isUrgent,
                            latitude: form.location?.latitude,
                            longitude: form.location?.longitude,
                          ),
                        ),
                      ),
                      onSuccess: (_) {
                        context.showAppMessage(
                            LocaleKeys.plannerBackendTaskCreated.tr());
                        context.pop();
                      },
                    );
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class StaffPlannerDecisionScreen extends StatelessWidget {
  const StaffPlannerDecisionScreen({super.key, required this.orderId});

  final String orderId;

  static bool _isWithContractor(PlannerTaskDetailEntity detail) =>
      detail.status == 'contractor' || detail.status == 'with_contractor';

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.plannerDecisionTitle.tr());
    final languageCode = context.locale.languageCode;
    return AppLoadView<PlannerTaskDetailEntity>(
      load: () => serviceLocator<GetPlannerTaskDetail>()(orderId),
      backRow: backRow,
      builder: (context, detail, reload) => BlocProvider(
        create: (_) => PlannerDecisionCubit(),
        child: BlocBuilder<PlannerDecisionCubit, PlannerDecisionState>(
          builder: (context, decision) {
            final cubit = context.read<PlannerDecisionCubit>();
            final isWithContractor = _isWithContractor(detail);
            return AppBackendAction(
              builder: (context, isBusy, send) {
                void done(String message) {
                  context.showAppMessage(message);
                  context.pop();
                }

                final options = <AppChoiceData>[
                  AppChoiceData(
                    icon: AppIcons.building2,
                    title: isWithContractor
                        ? LocaleKeys.plannerBackendContractorDoneOption.tr()
                        : LocaleKeys.plannerDecisionContractor.tr(),
                    line: isWithContractor
                        ? LocaleKeys.plannerBackendContractorDoneLine.tr()
                        : LocaleKeys.plannerDecisionContractorLine.tr(),
                  ),
                  AppChoiceData(
                    icon: AppIcons.repeat,
                    title: LocaleKeys.plannerDecisionAnotherTech.tr(),
                    line: LocaleKeys.plannerBackendAnotherTechnicianLine.tr(),
                  ),
                  AppChoiceData(
                    icon: AppIcons.circleX,
                    title: LocaleKeys.plannerDecisionClose.tr(),
                    line: LocaleKeys.plannerDecisionCloseLine.tr(),
                  ),
                ];
                final facts = <AppInfoLineData>[
                  if (detail.place != null)
                    AppInfoLineData(
                      icon: AppIcons.mapPin,
                      label: LocaleKeys.plannerTaskPlace.tr(),
                      value: detail.place!,
                    ),
                  if (detail.technicianName != null)
                    AppInfoLineData(
                      icon: AppIcons.user,
                      label: LocaleKeys.plannerDecisionTechnician.tr(),
                      value: detail.technicianName!,
                    ),
                ];
                final details = switch (decision.optionIndex) {
                  0 when !isWithContractor => PlannerDecisionDetailsWidget(
                      dateLabel: LocaleKeys.plannerBackendContractorDate.tr(),
                      dateLabels: [
                        for (final days in PlannerDecisionCubit.contractorDays)
                          dayAndDateOf(
                              DateTime.now().add(Duration(days: days)),
                              languageCode),
                      ],
                      dateIndex: decision.dayIndex,
                      onDateChanged: cubit.selectDay,
                      noteLabel: LocaleKeys.plannerBackendContractorNote.tr(),
                      noteHint:
                          LocaleKeys.plannerBackendContractorNoteHint.tr(),
                      noteController: cubit.noteController,
                    ),
                  0 => PlannerDecisionDetailsWidget(
                      noteLabel: LocaleKeys.plannerBackendDoneNote.tr(),
                      noteController: cubit.noteController,
                    ),
                  2 => PlannerDecisionDetailsWidget(
                      noteLabel: LocaleKeys.plannerBackendCloseReasonLabel.tr(),
                      noteHint: LocaleKeys.plannerBackendCloseReasonHint.tr(),
                      noteController: cubit.reasonController,
                    ),
                  _ => null,
                };

                void execute() {
                  final note = cubit.noteController.text.trim();
                  switch (decision.optionIndex) {
                    case 0 when isWithContractor:
                      send(
                        () => serviceLocator<CompletePlannerContractor>()(
                          CompletePlannerContractorParams(
                            orderId: orderId,
                            note: note.isEmpty
                                ? LocaleKeys.plannerBackendContractorDone.tr()
                                : note,
                            version: detail.version,
                          ),
                        ),
                        onSuccess: (_) => done(
                            LocaleKeys.plannerBackendContractorDone.tr()),
                      );
                    case 0:
                      send(
                        () => serviceLocator<AssignPlannerContractor>()(
                          AssignPlannerContractorParams(
                            orderId: orderId,
                            expectedOn: cubit.contractorDate,
                            note: note.isEmpty
                                ? LocaleKeys.plannerBackendContractorAssigned
                                    .tr()
                                : note,
                            version: detail.version,
                          ),
                        ),
                        onSuccess: (_) => done(
                            LocaleKeys.plannerBackendContractorAssigned.tr()),
                      );
                    case 1:
                      send(
                        () => serviceLocator<SendAnotherTechnician>()(
                          SendAnotherTechnicianParams(
                            orderId: orderId,
                            version: detail.version,
                          ),
                        ),
                        onSuccess: (_) => done(
                            LocaleKeys.plannerBackendTechnicianSent.tr()),
                      );
                    default:
                      final reason = cubit.reasonController.text.trim();
                      if (reason.isEmpty) {
                        context.showAppMessage(
                            LocaleKeys.plannerBackendFillCloseReason.tr());
                        return;
                      }
                      send(
                        () => serviceLocator<ClosePlannerOrder>()(
                          ClosePlannerOrderParams(
                            orderId: orderId,
                            reason: reason,
                            version: detail.version,
                          ),
                        ),
                        onSuccess: (_) =>
                            done(LocaleKeys.plannerBackendOrderClosed.tr()),
                      );
                  }
                }

                return AppScaffold(
                  backRow: backRow,
                  body: PlannerDecisionBody(
                    title: detail.title ?? TechBackendTexts.trade(detail.trade),
                    note: detail.note ??
                        detail.description ??
                        LocaleKeys.plannerBackendDecisionLine.tr(),
                    facts: facts,
                    options: options,
                    onOptionChanged: cubit.selectOption,
                    details: details,
                  ),
                  pinned: AppPinnedActions(
                    explanation: LocaleKeys.plannerDecisionHint.tr(),
                    primary: AppPrimaryButton(
                      label: LocaleKeys.plannerDecisionExecute.tr(),
                      icon: AppIcons.check,
                      isLoading: isBusy,
                      onPressed: execute,
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

/// «المهام المتكررة» with a backend: `recurring_tasks_list`; tapping a task
/// pauses or resumes it (`set_recurring_task_active`).
class StaffPlannerRecurringScreen extends StatelessWidget {
  const StaffPlannerRecurringScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.plannerRecurringTitle.tr());
    final languageCode = context.locale.languageCode;
    return AppLoadView<List<PlannerRecurringTaskEntity>>(
      load: () => StaffCompound.run(
          (compoundId) => serviceLocator<GetRecurringTasks>()(compoundId)),
      backRow: backRow,
      builder: (context, tasks, reload) => AppBackendAction(
        builder: (context, isBusy, send) => AppScaffold(
          backRow: backRow,
          body: PlannerRecurringBody(
            items: [
              for (final task in tasks)
                PlannerTaskEntity(
                  id: task.id,
                  icon: task.isActive ? AppIcons.repeat : AppIcons.pause,
                  title: [TechBackendTexts.trade(task.trade), task.place]
                      .whereType<String>()
                      .join(' · '),
                  line: task.isActive
                      ? (task.nextRunAt == null
                          ? ''
                          : LocaleKeys.plannerBackendNextRun.tr(namedArgs: {
                              'date':
                                  dayAndDateOf(task.nextRunAt!, languageCode),
                            }))
                      : LocaleKeys.plannerBackendPaused.tr(),
                ),
            ],
            onItemPressed: isBusy
                ? null
                : (item) {
                    final task = tasks.firstWhere((task) => task.id == item.id);
                    send(
                      () => serviceLocator<SetRecurringTaskActive>()(
                        SetRecurringTaskActiveParams(
                            taskId: task.id, active: !task.isActive),
                      ),
                      onSuccess: (_) => reload(),
                    );
                  },
          ),
        ),
      ),
    );
  }
}
