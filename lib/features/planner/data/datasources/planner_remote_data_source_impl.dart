import 'package:uuid/uuid.dart';

import '../../../../core/network/rpc_client.dart';
import '../../../../core/utils/json_x.dart';
import '../../domain/entities/planner_backend_entities.dart';
import 'planner_remote_data_source.dart';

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
          title: row.readStringOrNull('title'),
          unitName: row.readStringOrNull('unit_name'),
          technicianName: row.readStringOrNull('technician_name'),
          isUrgent: row.readBoolOrDefault('urgent'),
          dueAt: row.readLocalDateTimeOrNull('due_at'),
        ),
    ];
  }

  @override
  Future<List<PlannerDueRowEntity>> getDueTasks(int compoundId) async {
    final result = await _rpc.callRpcFunction(
      'planner_due_tasks',
      {'p_compound_id': compoundId},
    );
    return [
      if (result is List)
        for (final item in result)
          if (item is Map)
            () {
              final row = Map<String, dynamic>.from(item);
              return PlannerDueRowEntity(
                id: row.readStringOrDefault('id'),
                minutesLeft: row.readIntOrNull('minutes_left') ?? 0,
                title: row.readStringOrNull('title'),
                trade: row.readStringOrNull('trade'),
                place: row.readStringOrNull('place'),
                unitName: row.readStringOrNull('unit_name'),
                technicianName: row.readStringOrNull('technician_name'),
                isUrgent: row.readBoolOrDefault('urgent'),
              );
            }(),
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
          name: row.readStringOrNull('name') ??
              names[row.readIntOrNull('profile_id')],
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
    double? latitude,
    double? longitude,
  }) =>
      _rpc.callRpcFunction('create_planned_task', {
        'p_id': const Uuid().v7(),
        'p_compound_id': compoundId,
        'p_trade': trade,
        'p_place': place.trim(),
        'p_description': description.trim(),
        'p_urgent': urgent,
        if (latitude != null && longitude != null) ...{
          'p_latitude': latitude,
          'p_longitude': longitude,
        },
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
      preferredDate: detail.readLocalDateTimeOrNull('preferred_date'),
      preferredWindow: detail.readStringOrNull('preferred_window'),
      photoPaths: detail.readListOfStrings('photo_paths'),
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

  @override
  Future<List<PlannerAssignableTechnicianEntity>> getAssignableTechnicians(
      int compoundId) async {
    final rows = await _rpc.callRpcFunctionReturningList(
        'planner_technicians', {'p_compound_id': compoundId});
    return [
      for (final row in rows)
        PlannerAssignableTechnicianEntity(
          profileId: row.readIntOrNull('profile_id') ?? 0,
          name: row.readStringOrDefault('name'),
          phone: row.readStringOrNull('phone'),
          trade: row.readStringOrNull('trade'),
          openTasks: row.readIntOrNull('open_tasks') ?? 0,
          isOnShift: row.readBoolOrDefault('is_on_shift'),
        ),
    ];
  }

  @override
  Future<void> assignTechnician({
    required String orderId,
    required int technicianProfileId,
    required int version,
  }) =>
      _rpc.callRpcFunction('plan_assign_technician', {
        'p_id': orderId,
        'p_technician_profile_id': technicianProfileId,
        'p_expected_version': version,
      });

  @override
  Future<void> scheduleTask({
    required String orderId,
    required DateTime date,
    required String window,
    required int version,
  }) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return _rpc.callRpcFunction('plan_schedule', {
      'p_id': orderId,
      'p_preferred_date': '${date.year}-$month-$day',
      'p_preferred_window': window,
      'p_expected_version': version,
    });
  }
}
