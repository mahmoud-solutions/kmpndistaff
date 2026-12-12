import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import 'package:kmpndi_staff/core/config/app_env.dart';
import 'package:kmpndi_staff/core/di/service_locator.dart';
import 'package:kmpndi_staff/core/extensions/context_extensions.dart';
import 'package:kmpndi_staff/core/helpers/helper_functions.dart';
import 'package:kmpndi_staff/core/localization/locale_keys.dart';
import 'package:kmpndi_staff/core/network/rpc_client.dart';
import 'package:kmpndi_staff/core/result/result.dart';
import 'package:kmpndi_staff/core/theme/app_dimensions.dart';
import 'package:kmpndi_staff/core/theme/app_icons.dart';
import 'package:kmpndi_staff/core/theme/app_text_styles.dart';
import 'package:kmpndi_staff/core/usecase/usecase.dart';
import 'package:kmpndi_staff/core/utils/json_x.dart';
import 'package:kmpndi_staff/core/widgets/app_action_card.dart';
import 'package:kmpndi_staff/core/widgets/app_back_row.dart';
import 'package:kmpndi_staff/core/widgets/app_backend_action.dart';
import 'package:kmpndi_staff/core/widgets/app_card.dart';
import 'package:kmpndi_staff/core/widgets/app_choice_data.dart';
import 'package:kmpndi_staff/core/widgets/app_choice_list.dart';
import 'package:kmpndi_staff/core/widgets/app_detail_card.dart';
import 'package:kmpndi_staff/core/widgets/app_home_header.dart';
import 'package:kmpndi_staff/core/widgets/app_info_line_data.dart';
import 'package:kmpndi_staff/core/widgets/app_lime_tile.dart';
import 'package:kmpndi_staff/core/widgets/app_lime_tile_pair.dart';
import 'package:kmpndi_staff/core/widgets/app_list_row_card.dart';
import 'package:kmpndi_staff/core/widgets/app_load_view.dart';
import 'package:kmpndi_staff/core/widgets/app_messages.dart';
import 'package:kmpndi_staff/core/widgets/app_note_field.dart';
import 'package:kmpndi_staff/core/widgets/app_page_header.dart';
import 'package:kmpndi_staff/core/widgets/app_pinned_actions.dart';
import 'package:kmpndi_staff/core/widgets/app_primary_button.dart';
import 'package:kmpndi_staff/core/widgets/app_scaffold.dart';
import 'package:kmpndi_staff/core/widgets/app_secondary_button.dart';
import 'package:kmpndi_staff/core/widgets/app_section_header.dart';
import 'package:kmpndi_staff/core/widgets/app_selectable_chip_wrap.dart';
import 'package:kmpndi_staff/core/widgets/app_selectable_filter_chip_row.dart';
import 'package:kmpndi_staff/core/widgets/app_selectable_toggle_row.dart';
import 'package:kmpndi_staff/core/widgets/app_small_pill_button.dart';
import 'package:kmpndi_staff/core/widgets/app_spaced_column.dart';
import 'package:kmpndi_staff/core/widgets/app_status_chip.dart';
import 'package:kmpndi_staff/core/widgets/app_surface_scope.dart';
import 'package:kmpndi_staff/core/widgets/app_text_field.dart';
import 'package:kmpndi_staff/core/widgets/app_top_sheet.dart';
import 'package:kmpndi_staff/features/auth/presentation/navigation/staff_entry_navigation.dart';
import 'package:kmpndi_staff/features/auth/presentation/staff_compound.dart';
import 'package:kmpndi_staff/features/shift/presentation/helpers/shift_time_formatting.dart';
import 'package:kmpndi_staff/features/tech/presentation/backend/tech_backend_texts.dart';

/// Everything the Planner feature needs, created on first use.
void registerPlannerFeature() {
  serviceLocator
    ..registerLazySingleton<PlannerRemoteDataSource>(
      () => PlannerRemoteDataSourceImpl(serviceLocator<RpcClient>()),
    )
    ..registerLazySingleton<PlannerRepository>(
      () => PlannerRepositoryImpl(serviceLocator<PlannerRemoteDataSource>()),
    )
    ..registerLazySingleton(
        () => GetPlannerSummary(serviceLocator<PlannerRepository>()))
    ..registerLazySingleton(
        () => GetPlannerTasks(serviceLocator<PlannerRepository>()))
    ..registerLazySingleton(
        () => GetTechniciansOnShift(serviceLocator<PlannerRepository>()))
    ..registerLazySingleton(
        () => CreatePlannedTask(serviceLocator<PlannerRepository>()))
    ..registerLazySingleton(
        () => ClosePlannerOrder(serviceLocator<PlannerRepository>()))
    ..registerLazySingleton(
        () => SendAnotherTechnician(serviceLocator<PlannerRepository>()))
    ..registerLazySingleton(
        () => GetOrderVersion(serviceLocator<PlannerRepository>()))
    ..registerLazySingleton(
        () => GetRecurringTasks(serviceLocator<PlannerRepository>()))
    ..registerLazySingleton(
        () => SetRecurringTaskActive(serviceLocator<PlannerRepository>()))
    ..registerLazySingleton(
        () => GetPlannerTaskDetail(serviceLocator<PlannerRepository>()))
    ..registerLazySingleton(
        () => AssignPlannerContractor(serviceLocator<PlannerRepository>()))
    ..registerLazySingleton(
        () => CompletePlannerContractor(serviceLocator<PlannerRepository>()));
}

/// `planner_home`: running and waiting orders, and the orders that need the
/// planner's decision.
class PlannerSummaryEntity extends Equatable {
  const PlannerSummaryEntity({
    this.inProgressCount = 0,
    this.waitingForPartCount = 0,
    this.decisionOrderIds = const [],
  });

  final int inProgressCount;
  final int waitingForPartCount;
  final List<String> decisionOrderIds;

  @override
  List<Object?> get props =>
      [inProgressCount, waitingForPartCount, decisionOrderIds];
}

/// The filters of `planner_tasks`.
enum PlannerTasksFilter {
  inProgress('in_progress'),
  waitingForPart('waiting_for_part'),
  notSolved('not_solved'),
  noTechnician('no_technician'),
  done('done');

  const PlannerTasksFilter(this.code);

  final String code;
}

/// A row of `planner_tasks`.
class PlannerTaskRowEntity extends Equatable {
  const PlannerTaskRowEntity({
    required this.id,
    required this.status,
    this.place,
    this.technicianProfileId,
    this.trade,
  });

  final String id;
  final String status;
  final String? place;
  final int? technicianProfileId;
  final String? trade;

  @override
  List<Object?> get props => [id, status, technicianProfileId];
}

/// A technician on shift (`technicians_on_shift`) with the name from
/// `planner_staff`.
class PlannerTechnicianRowEntity extends Equatable {
  const PlannerTechnicianRowEntity({
    required this.profileId,
    required this.openTasks,
    required this.status,
    this.name,
    this.trade,
  });

  final int profileId;
  final int openTasks;

  /// available, break or outside.
  final String status;
  final String? name;
  final String? trade;

  @override
  List<Object?> get props => [profileId, openTasks, status, name];
}

/// A recurring task (`recurring_tasks_list`).
class PlannerRecurringTaskEntity extends Equatable {
  const PlannerRecurringTaskEntity({
    required this.id,
    required this.isActive,
    this.trade,
    this.place,
    this.description,
    this.frequency,
    this.nextRunAt,
  });

  final String id;
  final bool isActive;
  final String? trade;
  final String? place;
  final String? description;

  /// daily, weekly or monthly.
  final String? frequency;
  final DateTime? nextRunAt;

  @override
  List<Object?> get props => [id, isActive, nextRunAt];
}

class PlannerTaskDetailEntity extends Equatable {
  const PlannerTaskDetailEntity({
    required this.id,
    required this.status,
    required this.version,
    this.trade,
    this.place,
    this.unitName,
    this.title,
    this.description,
    this.visitWindow,
    this.note,
    this.createdAt,
    this.startedAt,
    this.dueAt,
    this.technicianProfileId,
    this.technicianName,
    this.technicianPhone,
    this.technicianTrade,
    this.technicianStatus,
  });

  final String id;
  final String status;
  final int version;
  final String? trade;
  final String? place;
  final String? unitName;
  final String? title;
  final String? description;
  final String? visitWindow;
  final String? note;
  final DateTime? createdAt;
  final DateTime? startedAt;
  final DateTime? dueAt;
  final int? technicianProfileId;
  final String? technicianName;
  final String? technicianPhone;
  final String? technicianTrade;
  final String? technicianStatus;

  @override
  List<Object?> get props => [
        id,
        status,
        version,
        trade,
        place,
        technicianProfileId,
        technicianName,
      ];
}

class PlannerTaskEntity {
  const PlannerTaskEntity(
      {required this.id,
      required this.icon,
      required this.title,
      required this.line});

  final String id;
  final IconData icon;
  final String title;
  final String line;
}

class PlannerTechnicianEntity {
  const PlannerTechnicianEntity({
    required this.letter,
    required this.name,
    required this.line,
    required this.statusIcon,
    required this.statusLabel,
  });

  final String letter;
  final String name;
  final String line;
  final IconData statusIcon;
  final String statusLabel;
}

abstract interface class PlannerRepository {
  /// planner_home.
  ResultFuture<PlannerSummaryEntity> getSummary(int compoundId);

  /// planner_tasks of one filter, oldest first.
  ResultFuture<List<PlannerTaskRowEntity>> getTasks(
      {required int compoundId, required PlannerTasksFilter filter});

  /// technicians_on_shift with the names of planner_staff.
  ResultFuture<List<PlannerTechnicianRowEntity>> getTechnicians(int compoundId);

  /// create_planned_task.
  ResultVoid createPlannedTask(
      {required int compoundId,
      required String trade,
      required String place,
      required String description,
      required bool urgent});

  /// plan_close: closes a not-solved order with a reason for the resident.
  ResultVoid closeOrder(
      {required String orderId, required String reason, required int version});

  /// plan_another_technician.
  ResultVoid sendAnotherTechnician(
      {required String orderId, required int version});

  /// The order's version from task_detail, sent back with every decision.
  ResultFuture<int> getOrderVersion(String orderId);

  /// recurring_tasks_list.
  ResultFuture<List<PlannerRecurringTaskEntity>> getRecurringTasks(
      int compoundId);

  /// set_recurring_task_active: pauses or resumes it.
  ResultVoid setRecurringTaskActive(
      {required String taskId, required bool active});

  /// task_detail and task_technician.
  ResultFuture<PlannerTaskDetailEntity> getTaskDetail(String orderId);

  /// plan_contractor.
  ResultVoid assignContractor(
      {required String orderId,
      required DateTime expectedOn,
      required String note,
      required int version});

  /// plan_contractor_done.
  ResultVoid completeContractor(
      {required String orderId, required String note, required int version});
}

class AssignPlannerContractorParams extends Equatable {
  const AssignPlannerContractorParams({
    required this.orderId,
    required this.expectedOn,
    required this.note,
    required this.version,
  });

  final String orderId;
  final DateTime expectedOn;
  final String note;
  final int version;

  @override
  List<Object?> get props => [orderId, expectedOn, note, version];
}

/// plan_contractor.
class AssignPlannerContractor
    extends UseCase<void, AssignPlannerContractorParams> {
  const AssignPlannerContractor(this._repository);

  final PlannerRepository _repository;

  @override
  ResultVoid call(AssignPlannerContractorParams params) =>
      _repository.assignContractor(
          orderId: params.orderId,
          expectedOn: params.expectedOn,
          note: params.note,
          version: params.version);
}

class ClosePlannerOrderParams extends Equatable {
  const ClosePlannerOrderParams({
    required this.orderId,
    required this.reason,
    required this.version,
  });

  final String orderId;
  final String reason;
  final int version;

  @override
  List<Object?> get props => [orderId, reason, version];
}

/// plan_close: closes a not-solved order with a reason for the resident.
class ClosePlannerOrder extends UseCase<void, ClosePlannerOrderParams> {
  const ClosePlannerOrder(this._repository);

  final PlannerRepository _repository;

  @override
  ResultVoid call(ClosePlannerOrderParams params) => _repository.closeOrder(
      orderId: params.orderId, reason: params.reason, version: params.version);
}

class CompletePlannerContractorParams extends Equatable {
  const CompletePlannerContractorParams({
    required this.orderId,
    required this.note,
    required this.version,
  });

  final String orderId;
  final String note;
  final int version;

  @override
  List<Object?> get props => [orderId, note, version];
}

/// plan_contractor_done.
class CompletePlannerContractor
    extends UseCase<void, CompletePlannerContractorParams> {
  const CompletePlannerContractor(this._repository);

  final PlannerRepository _repository;

  @override
  ResultVoid call(CompletePlannerContractorParams params) =>
      _repository.completeContractor(
          orderId: params.orderId, note: params.note, version: params.version);
}

class CreatePlannedTaskParams extends Equatable {
  const CreatePlannedTaskParams({
    required this.compoundId,
    required this.trade,
    required this.place,
    required this.description,
    required this.urgent,
  });

  final int compoundId;
  final String trade;
  final String place;
  final String description;
  final bool urgent;

  @override
  List<Object?> get props => [compoundId, trade, place, description, urgent];
}

/// create_planned_task.
class CreatePlannedTask extends UseCase<void, CreatePlannedTaskParams> {
  const CreatePlannedTask(this._repository);

  final PlannerRepository _repository;

  @override
  ResultVoid call(CreatePlannedTaskParams params) =>
      _repository.createPlannedTask(
          compoundId: params.compoundId,
          trade: params.trade,
          place: params.place,
          description: params.description,
          urgent: params.urgent);
}

/// The order's version from task_detail, sent back with every decision.
class GetOrderVersion extends UseCase<int, String> {
  const GetOrderVersion(this._repository);

  final PlannerRepository _repository;

  @override
  ResultFuture<int> call(String params) => _repository.getOrderVersion(params);
}

/// planner_home.
class GetPlannerSummary extends UseCase<PlannerSummaryEntity, int> {
  const GetPlannerSummary(this._repository);

  final PlannerRepository _repository;

  @override
  ResultFuture<PlannerSummaryEntity> call(int params) =>
      _repository.getSummary(params);
}

/// task_detail and task_technician.
class GetPlannerTaskDetail extends UseCase<PlannerTaskDetailEntity, String> {
  const GetPlannerTaskDetail(this._repository);

  final PlannerRepository _repository;

  @override
  ResultFuture<PlannerTaskDetailEntity> call(String params) =>
      _repository.getTaskDetail(params);
}

class GetPlannerTasksParams extends Equatable {
  const GetPlannerTasksParams({
    required this.compoundId,
    required this.filter,
  });

  final int compoundId;
  final PlannerTasksFilter filter;

  @override
  List<Object?> get props => [compoundId, filter];
}

/// planner_tasks of one filter, oldest first.
class GetPlannerTasks
    extends UseCase<List<PlannerTaskRowEntity>, GetPlannerTasksParams> {
  const GetPlannerTasks(this._repository);

  final PlannerRepository _repository;

  @override
  ResultFuture<List<PlannerTaskRowEntity>> call(GetPlannerTasksParams params) =>
      _repository.getTasks(
          compoundId: params.compoundId, filter: params.filter);
}

/// recurring_tasks_list.
class GetRecurringTasks extends UseCase<List<PlannerRecurringTaskEntity>, int> {
  const GetRecurringTasks(this._repository);

  final PlannerRepository _repository;

  @override
  ResultFuture<List<PlannerRecurringTaskEntity>> call(int params) =>
      _repository.getRecurringTasks(params);
}

/// technicians_on_shift with the names of planner_staff.
class GetTechniciansOnShift
    extends UseCase<List<PlannerTechnicianRowEntity>, int> {
  const GetTechniciansOnShift(this._repository);

  final PlannerRepository _repository;

  @override
  ResultFuture<List<PlannerTechnicianRowEntity>> call(int params) =>
      _repository.getTechnicians(params);
}

class SendAnotherTechnicianParams extends Equatable {
  const SendAnotherTechnicianParams({
    required this.orderId,
    required this.version,
  });

  final String orderId;
  final int version;

  @override
  List<Object?> get props => [orderId, version];
}

/// plan_another_technician.
class SendAnotherTechnician extends UseCase<void, SendAnotherTechnicianParams> {
  const SendAnotherTechnician(this._repository);

  final PlannerRepository _repository;

  @override
  ResultVoid call(SendAnotherTechnicianParams params) => _repository
      .sendAnotherTechnician(orderId: params.orderId, version: params.version);
}

class SetRecurringTaskActiveParams extends Equatable {
  const SetRecurringTaskActiveParams({
    required this.taskId,
    required this.active,
  });

  final String taskId;
  final bool active;

  @override
  List<Object?> get props => [taskId, active];
}

/// set_recurring_task_active: pauses or resumes it.
class SetRecurringTaskActive
    extends UseCase<void, SetRecurringTaskActiveParams> {
  const SetRecurringTaskActive(this._repository);

  final PlannerRepository _repository;

  @override
  ResultVoid call(SetRecurringTaskActiveParams params) => _repository
      .setRecurringTaskActive(taskId: params.taskId, active: params.active);
}

/// Calls of the Planner feature to the backend. Errors are thrown and
/// turned into a Failure by the repository.
abstract interface class PlannerRemoteDataSource {
  Future<PlannerSummaryEntity> getSummary(int compoundId);

  Future<List<PlannerTaskRowEntity>> getTasks(
      {required int compoundId, required PlannerTasksFilter filter});

  Future<List<PlannerTechnicianRowEntity>> getTechnicians(int compoundId);

  Future<void> createPlannedTask(
      {required int compoundId,
      required String trade,
      required String place,
      required String description,
      required bool urgent});

  Future<void> closeOrder(
      {required String orderId, required String reason, required int version});

  Future<void> sendAnotherTechnician(
      {required String orderId, required int version});

  Future<int> getOrderVersion(String orderId);

  Future<List<PlannerRecurringTaskEntity>> getRecurringTasks(int compoundId);

  Future<void> setRecurringTaskActive(
      {required String taskId, required bool active});

  Future<PlannerTaskDetailEntity> getTaskDetail(String orderId);

  Future<void> assignContractor(
      {required String orderId,
      required DateTime expectedOn,
      required String note,
      required int version});

  Future<void> completeContractor(
      {required String orderId, required String note, required int version});
}

/// Section W4-02 of the API guide (the maintenance planner).
class PlannerRemoteDataSourceImpl implements PlannerRemoteDataSource {
  PlannerRemoteDataSourceImpl(this._rpc);

  final RpcClient _rpc;

  /// planner_home: one row (in_progress, waiting_for_part, decision_list).
  @override
  Future<PlannerSummaryEntity> getSummary(int compoundId) async {
    final row = await _rpc.callRpcFunctionReturningObject(
          'planner_home',
          {'p_compound_id': compoundId},
        ) ??
        const <String, dynamic>{};
    return PlannerSummaryEntity(
      inProgressCount: row.readIntOrNull('in_progress') ?? 0,
      waitingForPartCount: row.readIntOrNull('waiting_for_part') ?? 0,
      decisionOrderIds: row.readListOfStrings('decision_list'),
    );
  }

  /// planner_tasks: (id, status, place, technician_profile_id, trade).
  @override
  Future<List<PlannerTaskRowEntity>> getTasks({
    required int compoundId,
    required PlannerTasksFilter filter,
  }) async {
    final rows = await _rpc.callRpcFunctionReturningList('planner_tasks', {
      'p_compound_id': compoundId,
      'p_filter': filter.code,
    });
    return [
      for (final row in rows)
        PlannerTaskRowEntity(
          id: row.readStringOrDefault('id'),
          status: row.readStringOrDefault('status'),
          place: row.readStringOrNull('place'),
          technicianProfileId: row.readIntOrNull('technician_profile_id'),
          trade: row.readStringOrNull('trade'),
        ),
    ];
  }

  /// technicians_on_shift (profile_id, trade, open_tasks, status) joined
  /// with planner_staff (profile_id, name_ar, name_en, phone).
  @override
  Future<List<PlannerTechnicianRowEntity>> getTechnicians(
      int compoundId) async {
    final params = {'p_compound_id': compoundId};
    final onShift =
        _rpc.callRpcFunctionReturningList('technicians_on_shift', params);
    final staff = _rpc.callRpcFunctionReturningList('planner_staff', params);
    final names = {
      for (final person in await staff)
        person.readIntOrNull('profile_id'):
            person.readStringOrNull('name_ar') ??
                person.readStringOrNull('name_en'),
    };
    return [
      for (final row in await onShift)
        PlannerTechnicianRowEntity(
          profileId: row.readIntOrNull('profile_id') ?? 0,
          openTasks: row.readIntOrNull('open_tasks') ?? 0,
          status: row.readStringOrDefault('status', 'available'),
          name: names[row.readIntOrNull('profile_id')],
          trade: row.readStringOrNull('trade'),
        ),
    ];
  }

  @override
  Future<void> createPlannedTask({
    required int compoundId,
    required String trade,
    required String place,
    required String description,
    required bool urgent,
  }) =>
      _rpc.callRpcFunction('create_planned_task', {
        'p_id': const Uuid().v7(),
        'p_compound_id': compoundId,
        'p_trade': trade,
        'p_place': place.trim(),
        'p_description': description.trim(),
        'p_urgent': urgent,
      });

  @override
  Future<void> closeOrder({
    required String orderId,
    required String reason,
    required int version,
  }) =>
      _rpc.callRpcFunction('plan_close', {
        'p_id': orderId,
        'p_reason': reason.trim(),
        'p_expected_version': version,
      });

  @override
  Future<void> sendAnotherTechnician({
    required String orderId,
    required int version,
  }) =>
      _rpc.callRpcFunction('plan_another_technician', {
        'p_id': orderId,
        'p_expected_version': version,
      });

  @override
  Future<int> getOrderVersion(String orderId) async {
    final detail = await _rpc
        .callRpcFunctionReturningObject('task_detail', {'p_id': orderId});
    final version = detail?.readIntOrNull('version');
    if (version == null) throw const FormatException('task_detail: no version');
    return version;
  }

  /// recurring_tasks_list: (id, trade, place, description, kind, frequency,
  /// weekday, day_of_month, at_time, next_run_at, is_active).
  @override
  Future<List<PlannerRecurringTaskEntity>> getRecurringTasks(
    int compoundId,
  ) async {
    final rows = await _rpc.callRpcFunctionReturningList(
      'recurring_tasks_list',
      {'p_compound_id': compoundId},
    );
    return [
      for (final row in rows)
        PlannerRecurringTaskEntity(
          id: row.readStringOrDefault('id'),
          isActive: row.readBoolOrDefault('is_active'),
          trade: row.readStringOrNull('trade'),
          place: row.readStringOrNull('place'),
          description: row.readStringOrNull('description'),
          frequency: row.readStringOrNull('frequency'),
          nextRunAt: row.readLocalDateTimeOrNull('next_run_at'),
        ),
    ];
  }

  @override
  Future<void> setRecurringTaskActive({
    required String taskId,
    required bool active,
  }) =>
      _rpc.callRpcFunction('set_recurring_task_active', {
        'p_id': taskId,
        'p_active': active,
      });

  @override
  Future<PlannerTaskDetailEntity> getTaskDetail(String orderId) async {
    final detailFuture =
        _rpc.callRpcFunctionReturningObject('task_detail', {'p_id': orderId});
    final techFuture = _rpc
        .callRpcFunctionReturningObject('task_technician', {'p_id': orderId});
    final detail = await detailFuture ?? const <String, dynamic>{};
    final tech = await techFuture ?? const <String, dynamic>{};
    return PlannerTaskDetailEntity(
      id: detail.readStringOrNull('id') ?? orderId,
      status: detail.readStringOrDefault('status'),
      version: detail.readIntOrNull('version') ?? 0,
      trade: detail.readStringOrNull('trade'),
      place: detail.readStringOrNull('place'),
      unitName: detail.readStringOrNull('unit_name'),
      title: detail.readStringOrNull('title'),
      description: detail.readStringOrNull('description'),
      visitWindow: detail.readStringOrNull('visit_window') ??
          detail.readStringOrNull('preferred_window'),
      note: detail.readStringOrNull('note') ??
          detail.readStringOrNull('technician_note') ??
          detail.readStringOrNull('last_note'),
      createdAt: detail.readLocalDateTimeOrNull('created_at'),
      startedAt: detail.readLocalDateTimeOrNull('started_at'),
      dueAt: detail.readLocalDateTimeOrNull('due_at'),
      technicianProfileId: tech.readIntOrNull('profile_id') ??
          detail.readIntOrNull('technician_profile_id'),
      technicianName: tech.readStringOrNull('name_ar') ??
          tech.readStringOrNull('name_en') ??
          tech.readStringOrNull('name'),
      technicianPhone: tech.readStringOrNull('phone'),
      technicianTrade:
          tech.readStringOrNull('trade') ?? detail.readStringOrNull('trade'),
      technicianStatus: tech.readStringOrNull('status'),
    );
  }

  @override
  Future<void> assignContractor({
    required String orderId,
    required DateTime expectedOn,
    required String note,
    required int version,
  }) {
    final month = expectedOn.month.toString().padLeft(2, '0');
    final day = expectedOn.day.toString().padLeft(2, '0');
    return _rpc.callRpcFunction('plan_contractor', {
      'p_id': orderId,
      'p_expected_on': '${expectedOn.year}-$month-$day',
      'p_note': note.trim(),
      'p_expected_version': version,
    });
  }

  @override
  Future<void> completeContractor({
    required String orderId,
    required String note,
    required int version,
  }) =>
      _rpc.callRpcFunction('plan_contractor_done', {
        'p_id': orderId,
        'p_note': note.trim(),
        'p_expected_version': version,
      });
}

class PlannerRepositoryImpl implements PlannerRepository {
  PlannerRepositoryImpl(this._remote);

  final PlannerRemoteDataSource _remote;

  @override
  ResultFuture<PlannerSummaryEntity> getSummary(int compoundId) =>
      runAndCatchFailure(() => _remote.getSummary(compoundId));

  @override
  ResultFuture<List<PlannerTaskRowEntity>> getTasks(
          {required int compoundId, required PlannerTasksFilter filter}) =>
      runAndCatchFailure(
          () => _remote.getTasks(compoundId: compoundId, filter: filter));

  @override
  ResultFuture<List<PlannerTechnicianRowEntity>> getTechnicians(
          int compoundId) =>
      runAndCatchFailure(() => _remote.getTechnicians(compoundId));

  @override
  ResultVoid createPlannedTask(
          {required int compoundId,
          required String trade,
          required String place,
          required String description,
          required bool urgent}) =>
      runAndCatchFailure(() => _remote.createPlannedTask(
          compoundId: compoundId,
          trade: trade,
          place: place,
          description: description,
          urgent: urgent));

  @override
  ResultVoid closeOrder(
          {required String orderId,
          required String reason,
          required int version}) =>
      runAndCatchFailure(() => _remote.closeOrder(
          orderId: orderId, reason: reason, version: version));

  @override
  ResultVoid sendAnotherTechnician(
          {required String orderId, required int version}) =>
      runAndCatchFailure(() =>
          _remote.sendAnotherTechnician(orderId: orderId, version: version));

  @override
  ResultFuture<int> getOrderVersion(String orderId) =>
      runAndCatchFailure(() => _remote.getOrderVersion(orderId));

  @override
  ResultFuture<List<PlannerRecurringTaskEntity>> getRecurringTasks(
          int compoundId) =>
      runAndCatchFailure(() => _remote.getRecurringTasks(compoundId));

  @override
  ResultVoid setRecurringTaskActive(
          {required String taskId, required bool active}) =>
      runAndCatchFailure(
          () => _remote.setRecurringTaskActive(taskId: taskId, active: active));

  @override
  ResultFuture<PlannerTaskDetailEntity> getTaskDetail(String orderId) =>
      runAndCatchFailure(() => _remote.getTaskDetail(orderId));

  @override
  ResultVoid assignContractor(
          {required String orderId,
          required DateTime expectedOn,
          required String note,
          required int version}) =>
      runAndCatchFailure(() => _remote.assignContractor(
          orderId: orderId,
          expectedOn: expectedOn,
          note: note,
          version: version));

  @override
  ResultVoid completeContractor(
          {required String orderId,
          required String note,
          required int version}) =>
      runAndCatchFailure(() => _remote.completeContractor(
          orderId: orderId, note: note, version: version));
}

abstract final class PlannerRoutes {
  static const String home = '/planner/home';
  static const String tasks = '/planner/tasks';
  static const String more = '/planner/more';
  static const String newTaskSegment = 'new-task';
  static const String newTask = '$home/$newTaskSegment';
  static const String dueTimesSegment = 'due-times';
  static const String dueTimes = '$more/$dueTimesSegment';
  static const String recurringSegment = 'recurring';
  static const String recurring = '$more/$recurringSegment';
  static const String idParam = 'id';
  static const String decisionSegment = 'decision/:$idParam';
  static const String taskSegment = 'task/:$idParam';

  static String decision(String id) => '$home/decision/$id';

  static String task(String id) => '$tasks/task/$id';

  static Widget? tabScreen(String segment, GoRouterState state) {
    switch (segment) {
      case 'home':
        return AppEnv.hasBackend
            ? const StaffPlannerHomeScreen()
            : const PlannerHomeScreen();
      case 'tasks':
        return AppEnv.hasBackend
            ? const StaffPlannerTasksScreen()
            : const PlannerTasksScreen();
      case 'technicians':
        return AppEnv.hasBackend
            ? const StaffPlannerTechniciansScreen()
            : const PlannerTechniciansScreen();
      case 'more':
        return const PlannerMoreScreen();
    }
    return null;
  }

  static List<RouteBase> subRoutes(
      String segment, GlobalKey<NavigatorState> rootNavigatorKey) {
    return switch (segment) {
      'home' => [
          GoRoute(
            path: newTaskSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => AppEnv.hasBackend
                ? const StaffPlannerNewTaskScreen()
                : const PlannerNewTaskScreen(),
          ),
          GoRoute(
            path: decisionSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => AppEnv.hasBackend
                ? StaffPlannerDecisionScreen(
                    orderId: state.pathParameters[idParam] ?? '')
                : PlannerDecisionScreen(
                    taskId: state.pathParameters[idParam] ?? ''),
          ),
        ],
      'tasks' => [
          GoRoute(
            path: taskSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => AppEnv.hasBackend
                ? StaffPlannerTaskScreen(
                    taskId: state.pathParameters[idParam] ?? '')
                : PlannerTaskScreen(
                    taskId: state.pathParameters[idParam] ?? ''),
          ),
        ],
      'more' => [
          GoRoute(
            path: dueTimesSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => const PlannerDueScreen(),
          ),
          GoRoute(
            path: recurringSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => AppEnv.hasBackend
                ? const StaffPlannerRecurringScreen()
                : const PlannerRecurringScreen(),
          ),
        ],
      _ => const [],
    };
  }
}

class PlannerDecisionBody extends StatelessWidget {
  const PlannerDecisionBody({
    super.key,
    required this.title,
    required this.note,
    required this.facts,
    required this.options,
    this.onOptionChanged,
  });

  final String title;
  final String note;
  final List<AppInfoLineData> facts;
  final List<AppChoiceData> options;
  final ValueChanged<int>? onOptionChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDetailCard(
            chipIcon: AppIcons.circleX,
            chipLabel: LocaleKeys.plannerHomeNotSolved.tr(),
            title: title,
            description: note,
            facts: facts,
          ),
          Gap.h24,
          Text(LocaleKeys.plannerDecisionYourDecision.tr(),
              style: AppTextStyles.label.tint(context.palette.textSecondary)),
          Gap.h8,
          AppChoiceList(choices: options, onChanged: onOptionChanged),
        ],
      ),
    );
  }
}

class PlannerDueBody extends StatelessWidget {
  const PlannerDueBody({super.key, required this.filters, required this.tasks});

  final List<String> filters;
  final List<(PlannerTaskEntity, String)> tasks;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSelectableFilterChipRow(labels: filters),
        Gap.h20,
        Padding(
          padding: AppSpace.screenHorizontal,
          child: AppSpacedColumn(
            children: [
              for (final (task, timeLeft) in tasks)
                PlannerDueRowWidget(task: task, timeLeft: timeLeft)
            ],
          ),
        ),
      ],
    );
  }
}

class PlannerDueRowWidget extends StatelessWidget {
  const PlannerDueRowWidget(
      {super.key, required this.task, required this.timeLeft, this.onPressed});

  final PlannerTaskEntity task;
  final String timeLeft;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return AppListRowCard(
      icon: task.icon,
      title: task.title,
      subtitle: task.line,
      onTap: onPressed ?? () {},
      trailing: SizedBox(
        width: AppSizes.timeLeftColumn,
        child: Text(
          timeLeft,
          textAlign: TextAlign.end,
          style: AppTextStyles.labelStrong.tint(context.palette.text),
        ),
      ),
    );
  }
}

class PlannerHomeBody extends StatelessWidget {
  const PlannerHomeBody({
    super.key,
    required this.staffName,
    required this.roleLine,
    required this.inProgressCount,
    required this.waitingPartCount,
    required this.decisionTitle,
    required this.decisionLine,
    this.onInProgressPressed,
    this.onDecidePressed,
    this.onNewTaskPressed,
  });

  final String staffName;
  final String roleLine;
  final int inProgressCount;
  final int waitingPartCount;
  final String decisionTitle;
  final String decisionLine;
  final VoidCallback? onInProgressPressed;
  final VoidCallback? onDecidePressed;
  final VoidCallback? onNewTaskPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTopSheet(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppHomeHeader(
                letter: firstLetter(staffName),
                greeting: LocaleKeys.commonGoodMorning
                    .tr(namedArgs: {'name': staffName.split(' ').first}),
                line: roleLine,
                onNotificationsPressed: () {},
              ),
              Gap.h24,
              AppLimeTilePair(
                startTile: AppLimeTile(
                  number: '$inProgressCount',
                  label: LocaleKeys.plannerHomeInProgress.tr(),
                  onTap: onInProgressPressed,
                ),
                endTile: AppLimeTile(
                    number: '$waitingPartCount',
                    label: LocaleKeys.plannerHomeWaitingPart.tr()),
              ),
            ],
          ),
        ),
        Padding(
          padding: AppSpace.screenHorizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppSectionHeader(
                  title: LocaleKeys.securityHomeNeedsDecision.tr()),
              AppActionCard(
                chipIcon: AppIcons.circleX,
                chipLabel: LocaleKeys.plannerHomeNotSolved.tr(),
                title: decisionTitle,
                line: decisionLine,
                buttonLabel: LocaleKeys.plannerHomeDecide.tr(),
                onPressed: onDecidePressed,
              ),
              Gap.h12,
              AppSecondaryButton(
                label: LocaleKeys.plannerHomeNewTask.tr(),
                icon: AppIcons.plus,
                onPressed: onNewTaskPressed,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class PlannerMoreBody extends StatelessWidget {
  const PlannerMoreBody(
      {super.key,
      this.onDueTimesPressed,
      this.onRecurringPressed,
      this.onSignOutPressed});

  final VoidCallback? onDueTimesPressed;
  final VoidCallback? onRecurringPressed;
  final VoidCallback? onSignOutPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(title: LocaleKeys.commonMore.tr()),
        Padding(
          padding: AppSpace.screenHorizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppSpacedColumn(
                children: [
                  AppListRowCard(
                      icon: AppIcons.clockAlert,
                      title: LocaleKeys.plannerDueTitle.tr(),
                      onTap: onDueTimesPressed),
                  AppListRowCard(
                    icon: AppIcons.calendarClock,
                    title: LocaleKeys.plannerRecurringTitle.tr(),
                    onTap: onRecurringPressed,
                  ),
                ],
              ),
              Gap.h24,
              AppSecondaryButton(
                label: LocaleKeys.commonSignOut.tr(),
                icon: AppIcons.logOut,
                onPressed: onSignOutPressed,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class PlannerNewTaskBody extends StatelessWidget {
  const PlannerNewTaskBody({
    super.key,
    required this.trades,
    required this.initialTradeIndex,
    required this.initialPlace,
    this.onTradeChanged,
    this.onUrgentChanged,
    this.placeController,
    this.descriptionController,
  });

  final List<String> trades;
  final int initialTradeIndex;
  final String initialPlace;
  final ValueChanged<int>? onTradeChanged;
  final ValueChanged<bool>? onUrgentChanged;
  final TextEditingController? placeController;
  final TextEditingController? descriptionController;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(LocaleKeys.plannerNewTaskTrade.tr(),
                    style: AppTextStyles.label.tint(palette.textSecondary)),
                Gap.h8,
                AppSelectableChipWrap(
                    labels: trades,
                    initialIndex: initialTradeIndex,
                    onSelected: onTradeChanged,
                    isOnCard: true),
                Gap.h16,
                AppTextField(
                  label: LocaleKeys.plannerNewTaskPlace.tr(),
                  icon: AppIcons.mapPin,
                  controller: placeController,
                  initialValue: placeController == null ? initialPlace : null,
                  helper: LocaleKeys.plannerNewTaskPlaceHelper.tr(),
                ),
              ],
            ),
          ),
          Gap.h12,
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppNoteField(
                  label: LocaleKeys.plannerNewTaskDescription.tr(),
                  hint: LocaleKeys.plannerNewTaskDescriptionHint.tr(),
                  controller: descriptionController,
                  isOnCard: true,
                ),
                Gap.h8,
                AppSelectableToggleRow(
                  title: LocaleKeys.plannerNewTaskUrgent.tr(),
                  line: LocaleKeys.plannerNewTaskUrgentLine.tr(),
                  onChanged: onUrgentChanged,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class PlannerRecurringBody extends StatelessWidget {
  const PlannerRecurringBody(
      {super.key, required this.items, this.onItemPressed});

  final List<PlannerTaskEntity> items;
  final ValueChanged<PlannerTaskEntity>? onItemPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: AppSpacedColumn(
        children: [
          for (final item in items)
            AppListRowCard(
              icon: item.icon,
              title: item.title,
              subtitle: item.line,
              onTap: onItemPressed == null ? () {} : () => onItemPressed!(item),
            ),
        ],
      ),
    );
  }
}

class PlannerTaskBody extends StatelessWidget {
  const PlannerTaskBody({
    super.key,
    required this.workingSince,
    required this.title,
    required this.description,
    required this.facts,
    required this.technicianLetter,
    required this.technicianName,
    required this.technicianLine,
    this.onCallPressed,
  });

  final String workingSince;
  final String title;
  final String description;
  final List<AppInfoLineData> facts;
  final String technicianLetter;
  final String technicianName;
  final String technicianLine;
  final VoidCallback? onCallPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDetailCard(
            chipIcon: AppIcons.timer,
            chipLabel: workingSince,
            title: title,
            description: description,
            facts: facts,
          ),
          Gap.h12,
          AppListRowCard(
            letter: technicianLetter,
            title: technicianName,
            subtitle: technicianLine,
            trailing: AppSmallPillButton(
              label: LocaleKeys.commonCall.tr(),
              icon: AppIcons.phone,
              onPressed: onCallPressed ?? () {},
            ),
          ),
        ],
      ),
    );
  }
}

class PlannerTasksBody extends StatelessWidget {
  const PlannerTasksBody(
      {super.key,
      required this.filters,
      this.onFilterChanged,
      required this.tasks,
      this.onTaskPressed});

  final List<String> filters;
  final ValueChanged<int>? onFilterChanged;
  final List<PlannerTaskEntity> tasks;
  final ValueChanged<PlannerTaskEntity>? onTaskPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(
            title: LocaleKeys.plannerTasksTitle.tr(),
            subtitle: LocaleKeys.plannerTasksSubtitle.tr()),
        AppSelectableFilterChipRow(
            labels: filters, onSelected: onFilterChanged),
        Gap.h20,
        Padding(
          padding: AppSpace.screenHorizontal,
          child: AppSpacedColumn(
            children: [
              for (final task in tasks)
                AppListRowCard(
                  icon: task.icon,
                  title: task.title,
                  subtitle: task.line,
                  onTap:
                      onTaskPressed == null ? null : () => onTaskPressed!(task),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class PlannerTechniciansBody extends StatelessWidget {
  const PlannerTechniciansBody(
      {super.key,
      required this.filters,
      this.onFilterChanged,
      required this.technicians});

  final List<String> filters;
  final ValueChanged<int>? onFilterChanged;
  final List<PlannerTechnicianEntity> technicians;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(
          title: LocaleKeys.plannerTechniciansTitle.tr(),
          subtitle: LocaleKeys.plannerTechniciansSubtitle.tr(),
        ),
        AppSelectableFilterChipRow(
            labels: filters, onSelected: onFilterChanged),
        Gap.h20,
        Padding(
          padding: AppSpace.screenHorizontal,
          child: AppSpacedColumn(
            children: [
              for (final technician in technicians)
                AppListRowCard(
                  letter: technician.letter,
                  title: technician.name,
                  subtitle: technician.line,
                  trailing: AppStatusChip(
                      icon: technician.statusIcon,
                      label: technician.statusLabel),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class PlannerDecisionScreen extends StatelessWidget {
  const PlannerDecisionScreen({super.key, required this.taskId});

  final String taskId;

  List<AppChoiceData> get _options => [
        AppChoiceData(
          icon: AppIcons.building2,
          title: LocaleKeys.plannerDecisionContractor.tr(),
          line: LocaleKeys.plannerDecisionContractorLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.repeat,
          title: LocaleKeys.plannerDecisionAnotherTech.tr(),
          line: LocaleKeys.plannerSampleAnotherElectrician.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.circleX,
          title: LocaleKeys.plannerDecisionClose.tr(),
          line: LocaleKeys.plannerDecisionCloseLine.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.plannerDecisionTitle.tr()),
      body: PlannerDecisionBody(
        title: LocaleKeys.plannerSampleCorridorLight.tr(),
        note: LocaleKeys.plannerSampleTechNote.tr(),
        facts: [
          AppInfoLineData(
            icon: AppIcons.user,
            label: LocaleKeys.plannerDecisionTechnician.tr(),
            value: LocaleKeys.plannerSampleHassanTrade.tr(),
          ),
        ],
        options: _options,
      ),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.plannerDecisionHint.tr(),
        primary: AppPrimaryButton(
          label: LocaleKeys.plannerDecisionExecute.tr(),
          icon: AppIcons.check,
          onPressed: () => context.go(PlannerRoutes.home),
        ),
      ),
    );
  }
}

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

class PlannerHomeScreen extends StatelessWidget {
  const PlannerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      surface: AppSurface.dark,
      hasTabBar: true,
      extendsBehindStatusBar: true,
      body: PlannerHomeBody(
        staffName: StaffCompound.nameOr(
          LocaleKeys.rolesPlannerStaff.tr(),
          languageCode: context.locale.languageCode,
        ),
        roleLine: LocaleKeys.commonRoleLine.tr(
          namedArgs: {
            'role': LocaleKeys.rolesPlannerTitle.tr(),
            'post': LocaleKeys.rolesPlannerPost.tr()
          },
        ),
        inProgressCount: 14,
        waitingPartCount: 3,
        decisionTitle: LocaleKeys.plannerSampleCorridorLight.tr(),
        decisionLine: LocaleKeys.plannerSampleCorridorLine.tr(),
        onInProgressPressed: () => context.go(PlannerRoutes.tasks),
        onDecidePressed: () =>
            context.push(PlannerRoutes.decision('corridor-light')),
        onNewTaskPressed: () => context.push(PlannerRoutes.newTask),
      ),
    );
  }
}

class PlannerMoreScreen extends StatelessWidget {
  const PlannerMoreScreen({super.key});

  Future<void> _signOut(BuildContext context) async {
    final isConfirmed = await showAppConfirmSheet(
      context,
      icon: AppIcons.logOut,
      title: LocaleKeys.commonSignOutTitle.tr(),
      message: LocaleKeys.commonSignOutLine.tr(),
      confirmLabel: LocaleKeys.commonSignOut.tr(),
      confirmIcon: AppIcons.logOut,
    );
    if (isConfirmed && context.mounted) {
      await StaffEntryNavigation.signOutAndLeave(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      surface: AppSurface.light,
      hasTabBar: true,
      body: PlannerMoreBody(
        onDueTimesPressed: () => context.push(PlannerRoutes.dueTimes),
        onRecurringPressed: () => context.push(PlannerRoutes.recurring),
        onSignOutPressed: () => _signOut(context),
      ),
    );
  }
}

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

class PlannerTechniciansScreen extends StatelessWidget {
  const PlannerTechniciansScreen({super.key});

  List<PlannerTechnicianEntity> get _technicians {
    final available = LocaleKeys.plannerTechniciansAvailable.tr();
    return [
      PlannerTechnicianEntity(
        letter: LocaleKeys.plannerSampleTamerLetter.tr(),
        name: LocaleKeys.plannerSampleTamerName.tr(),
        line: LocaleKeys.plannerSampleTamerLine.tr(),
        statusIcon: AppIcons.circleCheck,
        statusLabel: available,
      ),
      PlannerTechnicianEntity(
        letter: LocaleKeys.plannerSampleAhmedLetter.tr(),
        name: LocaleKeys.plannerSampleAhmedName.tr(),
        line: LocaleKeys.plannerSampleAhmedLine.tr(),
        statusIcon: AppIcons.coffee,
        statusLabel: LocaleKeys.plannerTechniciansOnBreak.tr(),
      ),
      PlannerTechnicianEntity(
        letter: LocaleKeys.plannerSampleHassanLetter.tr(),
        name: LocaleKeys.plannerSampleHassanName.tr(),
        line: LocaleKeys.plannerSampleHassanLine.tr(),
        statusIcon: AppIcons.circleCheck,
        statusLabel: available,
      ),
      PlannerTechnicianEntity(
        letter: LocaleKeys.plannerSampleMohamedLetter.tr(),
        name: LocaleKeys.plannerSampleMohamedName.tr(),
        line: LocaleKeys.plannerSampleMohamedLine.tr(),
        statusIcon: AppIcons.circleCheck,
        statusLabel: available,
      ),
      PlannerTechnicianEntity(
        letter: LocaleKeys.plannerSampleKarimLetter.tr(),
        name: LocaleKeys.plannerSampleKarimName.tr(),
        line: LocaleKeys.plannerSampleKarimLine.tr(),
        statusIcon: AppIcons.truck,
        statusLabel: LocaleKeys.plannerTechniciansOutside.tr(),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      hasTabBar: true,
      body: PlannerTechniciansBody(
        filters: [
          LocaleKeys.commonAll.tr(),
          LocaleKeys.plannerNewTaskPlumbing.tr(),
          LocaleKeys.plannerNewTaskElectricity.tr(),
          LocaleKeys.plannerNewTaskAc.tr(),
        ],
        technicians: _technicians,
      ),
    );
  }
}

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

/// «المهام» with a backend: `planner_tasks` per filter.
class StaffPlannerTasksScreen extends StatefulWidget {
  const StaffPlannerTasksScreen({super.key});

  @override
  State<StaffPlannerTasksScreen> createState() =>
      _StaffPlannerTasksScreenState();
}

class _StaffPlannerTasksScreenState extends State<StaffPlannerTasksScreen> {
  PlannerTasksFilter _filter = PlannerTasksFilter.inProgress;

  @override
  Widget build(BuildContext context) {
    final filter = _filter;
    return AppLoadView<List<PlannerTaskRowEntity>>(
      key: ValueKey(filter),
      load: () => StaffCompound.run(
        (compoundId) => serviceLocator<GetPlannerTasks>()(
            GetPlannerTasksParams(compoundId: compoundId, filter: filter)),
      ),
      hasTabBar: true,
      builder: (context, rows, reload) => AppScaffold(
        hasTabBar: true,
        body: PlannerTasksBody(
          filters: [
            LocaleKeys.plannerTasksFilterInProgress.tr(),
            LocaleKeys.plannerTasksFilterWaitingPart.tr(),
            LocaleKeys.plannerTasksFilterNotSolved.tr(),
            LocaleKeys.plannerTasksFilterNoTechnician.tr(),
            LocaleKeys.plannerTasksFilterDone.tr(),
          ],
          onFilterChanged: (index) =>
              setState(() => _filter = PlannerTasksFilter.values[index]),
          tasks: [
            for (final row in rows)
              PlannerTaskEntity(
                id: row.id,
                icon: AppIcons.wrench,
                title: TechBackendTexts.trade(row.trade),
                line: [
                  row.place,
                  if (row.technicianProfileId case final id?)
                    LocaleKeys.plannerBackendTechnicianNumber
                        .tr(namedArgs: {'id': '$id'}),
                ].whereType<String>().join(' · '),
              ),
          ],
          onTaskPressed: (task) => context.push(PlannerRoutes.task(task.id)),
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
        body: PlannerTechniciansBody(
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
