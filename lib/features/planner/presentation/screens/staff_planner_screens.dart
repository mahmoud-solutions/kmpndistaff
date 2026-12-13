import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' hide State;
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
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
import '../planner_routes.dart';
import '../widgets/planner_decision/planner_decision_body.dart';
import '../widgets/planner_home/planner_home_body.dart';
import '../widgets/planner_new_task/planner_new_task_body.dart';
import '../widgets/planner_recurring/planner_recurring_body.dart';
import '../widgets/planner_tasks/planner_tasks_body.dart';
import '../widgets/planner_technicians/planner_technicians_body.dart';

/// The planner's home with a backend (`planner_home`).
class StaffPlannerHomeScreen extends StatelessWidget {
  const StaffPlannerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppLoadView<PlannerSummaryEntity>(
      load: () => StaffCompound.run(
          (compoundId) => serviceLocator<GetPlannerSummary>()(compoundId)),
      surface: AppSurface.dark,
      hasTabBar: true,
      refreshEvery: const Duration(minutes: 1),
      builder: (context, summary, reload) {
        final decisions = summary.decisionOrderIds;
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
                .tr(namedArgs: {'count': '${decisions.length}'}),
            decisionLine: decisions.isEmpty
                ? LocaleKeys.plannerBackendNoDecisions.tr()
                : LocaleKeys.plannerBackendDecisionsLine.tr(),
            onInProgressPressed: () => context.go(PlannerRoutes.tasks),
            onDecidePressed: decisions.isEmpty
                ? null
                : () => context.push(PlannerRoutes.decision(decisions.first)),
            onNewTaskPressed: () => context.push(PlannerRoutes.newTask),
          ),
        );
      },
    );
  }
}

typedef _PlannerTaskLists = Map<PlannerTasksFilter, List<PlannerTaskRowEntity>>;

class StaffPlannerTasksScreen extends StatelessWidget {
  const StaffPlannerTasksScreen({super.key});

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
        create: (_) => SelectionCubit(),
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

/// «مهمة جديدة» with a backend: `create_planned_task`.
class StaffPlannerNewTaskScreen extends StatefulWidget {
  const StaffPlannerNewTaskScreen({super.key});

  @override
  State<StaffPlannerNewTaskScreen> createState() =>
      _StaffPlannerNewTaskScreenState();
}

class _StaffPlannerNewTaskScreenState extends State<StaffPlannerNewTaskScreen> {
  static const List<String> _tradeCodes = [
    'plumbing',
    'electricity',
    'ac',
    'cleaning',
  ];

  final TextEditingController _placeController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  int _tradeIndex = 0;
  bool _isUrgent = false;

  @override
  void dispose() {
    _placeController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
          initialTradeIndex: _tradeIndex,
          initialPlace: '',
          onTradeChanged: (index) => _tradeIndex = index,
          onUrgentChanged: (value) => _isUrgent = value,
          placeController: _placeController,
          descriptionController: _descriptionController,
        ),
        pinned: AppPinnedActions(
          primary: AppPrimaryButton(
            label: LocaleKeys.plannerNewTaskCreate.tr(),
            icon: AppIcons.plus,
            isLoading: isBusy,
            onPressed: () {
              if (_placeController.text.trim().isEmpty ||
                  _descriptionController.text.trim().isEmpty) {
                context.showAppMessage(
                    LocaleKeys.plannerBackendFillPlaceAndDescription.tr());
                return;
              }
              send(
                () => StaffCompound.run(
                  (compoundId) => serviceLocator<CreatePlannedTask>()(
                    CreatePlannedTaskParams(
                      compoundId: compoundId,
                      trade: _tradeCodes[_tradeIndex],
                      place: _placeController.text,
                      description: _descriptionController.text,
                      urgent: _isUrgent,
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
  }
}

class StaffPlannerDecisionScreen extends StatefulWidget {
  const StaffPlannerDecisionScreen({super.key, required this.orderId});

  final String orderId;

  @override
  State<StaffPlannerDecisionScreen> createState() =>
      _StaffPlannerDecisionScreenState();
}

class _StaffPlannerDecisionScreenState
    extends State<StaffPlannerDecisionScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.plannerDecisionTitle.tr());
    return AppLoadView<PlannerTaskDetailEntity>(
      load: () => serviceLocator<GetPlannerTaskDetail>()(widget.orderId),
      backRow: backRow,
      builder: (context, detail, reload) => AppBackendAction(
        builder: (context, isBusy, send) {
          void done(String message) {
            context.showAppMessage(message);
            context.pop();
          }

          final isWithContractor = detail.status == 'contractor' ||
              detail.status == 'with_contractor';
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

          return AppScaffold(
            backRow: backRow,
            body: PlannerDecisionBody(
              title: detail.title ?? TechBackendTexts.trade(detail.trade),
              note: detail.note ??
                  detail.description ??
                  LocaleKeys.plannerBackendDecisionLine.tr(),
              facts: facts,
              options: options,
              onOptionChanged: (index) =>
                  setState(() => _selectedIndex = index),
            ),
            pinned: AppPinnedActions(
              explanation: LocaleKeys.plannerDecisionHint.tr(),
              primary: AppPrimaryButton(
                label: LocaleKeys.plannerDecisionExecute.tr(),
                icon: AppIcons.check,
                isLoading: isBusy,
                onPressed: () {
                  if (_selectedIndex == 0) {
                    if (isWithContractor) {
                      send(
                        () => serviceLocator<CompletePlannerContractor>()(
                          CompletePlannerContractorParams(
                            orderId: widget.orderId,
                            note: LocaleKeys.plannerBackendContractorDone.tr(),
                            version: detail.version,
                          ),
                        ),
                        onSuccess: (_) => done(
                          LocaleKeys.plannerBackendContractorDone.tr(),
                        ),
                      );
                    } else {
                      send(
                        () => serviceLocator<AssignPlannerContractor>()(
                          AssignPlannerContractorParams(
                            orderId: widget.orderId,
                            expectedOn:
                                DateTime.now().add(const Duration(days: 2)),
                            note: LocaleKeys
                                .plannerBackendContractorExpectedDays
                                .tr(),
                            version: detail.version,
                          ),
                        ),
                        onSuccess: (_) => done(
                          LocaleKeys.plannerBackendContractorAssigned.tr(),
                        ),
                      );
                    }
                  } else if (_selectedIndex == 1) {
                    send(
                      () => serviceLocator<SendAnotherTechnician>()(
                        SendAnotherTechnicianParams(
                          orderId: widget.orderId,
                          version: detail.version,
                        ),
                      ),
                      onSuccess: (_) => done(
                        LocaleKeys.plannerBackendTechnicianSent.tr(),
                      ),
                    );
                  } else {
                    send(
                      () => serviceLocator<ClosePlannerOrder>()(
                        ClosePlannerOrderParams(
                          orderId: widget.orderId,
                          reason: LocaleKeys.plannerBackendCloseReason.tr(),
                          version: detail.version,
                        ),
                      ),
                      onSuccess: (_) => done(
                        LocaleKeys.plannerBackendOrderClosed.tr(),
                      ),
                    );
                  }
                },
              ),
            ),
          );
        },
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
