import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' hide State;
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import 'package:kmpndi_staff/core/config/app_env.dart';
import 'package:kmpndi_staff/core/di/service_locator.dart';
import 'package:kmpndi_staff/core/extensions/context_extensions.dart';
import 'package:kmpndi_staff/core/helpers/call_contact.dart';
import 'package:kmpndi_staff/core/helpers/helper_functions.dart';
import 'package:kmpndi_staff/core/localization/locale_keys.dart';
import 'package:kmpndi_staff/core/location/location_choice.dart';
import 'package:kmpndi_staff/core/location/picked_location.dart';
import 'package:kmpndi_staff/core/network/rpc_client.dart';
import 'package:kmpndi_staff/core/network/storage_files.dart';
import 'package:kmpndi_staff/core/presentation/selection_cubit.dart';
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
import 'package:kmpndi_staff/core/widgets/app_photo_viewer_screen.dart';
import 'package:kmpndi_staff/core/widgets/app_pinned_actions.dart';
import 'package:kmpndi_staff/core/widgets/app_primary_button.dart';
import 'package:kmpndi_staff/core/widgets/app_scaffold.dart';
import 'package:kmpndi_staff/core/widgets/app_secondary_button.dart';
import 'package:kmpndi_staff/core/widgets/app_section_header.dart';
import 'package:kmpndi_staff/core/widgets/app_selectable_chip_wrap.dart';
import 'package:kmpndi_staff/core/widgets/app_selectable_filter_chip_row.dart';
import 'package:kmpndi_staff/core/widgets/app_selectable_toggle_row.dart';
import 'package:kmpndi_staff/core/widgets/app_sheet_list_row.dart';
import 'package:kmpndi_staff/core/widgets/app_small_pill_button.dart';
import 'package:kmpndi_staff/core/widgets/app_spaced_column.dart';
import 'package:kmpndi_staff/core/widgets/app_status_body.dart';
import 'package:kmpndi_staff/core/widgets/app_status_chip.dart';
import 'package:kmpndi_staff/core/widgets/app_surface_scope.dart';
import 'package:kmpndi_staff/core/widgets/app_text_field.dart';
import 'package:kmpndi_staff/core/widgets/app_top_sheet.dart';
import 'package:kmpndi_staff/features/auth/presentation/navigation/staff_entry_navigation.dart';
import 'package:kmpndi_staff/features/auth/presentation/staff_compound.dart';
import 'package:kmpndi_staff/features/gate/presentation/screens/gate_notifications_screen.dart';
import 'package:kmpndi_staff/features/gate/presentation/screens/staff_gate_notifications_screen.dart';
import 'package:kmpndi_staff/features/notifications/domain/usecases/get_unread_notification_count.dart';
import 'package:kmpndi_staff/features/shift/presentation/helpers/shift_time_formatting.dart';
import 'package:kmpndi_staff/features/tech/domain/entities/tech_work_order_entity.dart';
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
        () => GetPlannerDueTasks(serviceLocator<PlannerRepository>()))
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
        () => CompletePlannerContractor(serviceLocator<PlannerRepository>()))
    ..registerLazySingleton(
        () => GetAssignableTechnicians(serviceLocator<PlannerRepository>()))
    ..registerLazySingleton(
        () => AssignPlannerTechnician(serviceLocator<PlannerRepository>()))
    ..registerLazySingleton(
        () => SchedulePlannerTask(serviceLocator<PlannerRepository>()));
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
    this.title,
    this.unitName,
    this.technicianName,
    this.isUrgent = false,
    this.dueAt,
  });

  final String id;
  final String status;
  final String? place;
  final int? technicianProfileId;
  final String? trade;
  final String? title;
  final String? unitName;
  final String? technicianName;
  final bool isUrgent;
  final DateTime? dueAt;

  @override
  List<Object?> get props => [id, status, technicianProfileId, title];
}

class PlannerDueRowEntity extends Equatable {
  const PlannerDueRowEntity({
    required this.id,
    required this.minutesLeft,
    this.title,
    this.trade,
    this.place,
    this.unitName,
    this.technicianName,
    this.isUrgent = false,
  });

  final String id;
  final int minutesLeft;
  final String? title;
  final String? trade;
  final String? place;
  final String? unitName;
  final String? technicianName;
  final bool isUrgent;

  @override
  List<Object?> get props => [id, minutesLeft];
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
    this.preferredDate,
    this.preferredWindow,
    this.photoPaths = const [],
  });

  final String id;
  final String status;
  final int version;
  final DateTime? preferredDate;
  final String? preferredWindow;
  final List<String> photoPaths;

  bool get canAssign =>
      status == 'new' ||
      status == 'no_technician' ||
      status == 'not_solved' ||
      status == 'reopened';

  bool get canSchedule =>
      status != 'done' && status != 'cancelled' && status != 'closed';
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

class PlannerAssignableTechnicianEntity extends Equatable {
  const PlannerAssignableTechnicianEntity({
    required this.profileId,
    required this.name,
    this.phone,
    this.trade,
    this.openTasks = 0,
    this.isOnShift = false,
  });

  final int profileId;
  final String name;
  final String? phone;
  final String? trade;
  final int openTasks;
  final bool isOnShift;

  @override
  List<Object?> get props => [profileId, name, phone, trade, openTasks, isOnShift];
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
      required bool urgent,
      double? latitude,
      double? longitude});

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

  ResultFuture<List<PlannerDueRowEntity>> getDueTasks(int compoundId);

  ResultFuture<List<PlannerAssignableTechnicianEntity>>
      getAssignableTechnicians(int compoundId);

  ResultVoid assignTechnician(
      {required String orderId,
      required int technicianProfileId,
      required int version});

  ResultVoid scheduleTask(
      {required String orderId,
      required DateTime date,
      required String window,
      required int version});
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

class AssignPlannerTechnicianParams extends Equatable {
  const AssignPlannerTechnicianParams({
    required this.orderId,
    required this.technicianProfileId,
    required this.version,
  });

  final String orderId;
  final int technicianProfileId;
  final int version;

  @override
  List<Object?> get props => [orderId, technicianProfileId, version];
}

class AssignPlannerTechnician
    extends UseCase<void, AssignPlannerTechnicianParams> {
  const AssignPlannerTechnician(this._repository);

  final PlannerRepository _repository;

  @override
  ResultVoid call(AssignPlannerTechnicianParams params) =>
      _repository.assignTechnician(
          orderId: params.orderId,
          technicianProfileId: params.technicianProfileId,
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
    this.latitude,
    this.longitude,
  });

  final int compoundId;
  final String trade;
  final String place;
  final String description;
  final bool urgent;
  final double? latitude;
  final double? longitude;

  @override
  List<Object?> get props =>
      [compoundId, trade, place, description, urgent, latitude, longitude];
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
          urgent: params.urgent,
          latitude: params.latitude,
          longitude: params.longitude);
}

class GetAssignableTechnicians
    extends UseCase<List<PlannerAssignableTechnicianEntity>, int> {
  const GetAssignableTechnicians(this._repository);

  final PlannerRepository _repository;

  @override
  ResultFuture<List<PlannerAssignableTechnicianEntity>> call(int params) =>
      _repository.getAssignableTechnicians(params);
}

/// The order's version from task_detail, sent back with every decision.
class GetOrderVersion extends UseCase<int, String> {
  const GetOrderVersion(this._repository);

  final PlannerRepository _repository;

  @override
  ResultFuture<int> call(String params) => _repository.getOrderVersion(params);
}

class GetPlannerDueTasks extends UseCase<List<PlannerDueRowEntity>, int> {
  const GetPlannerDueTasks(this._repository);

  final PlannerRepository _repository;

  @override
  ResultFuture<List<PlannerDueRowEntity>> call(int params) =>
      _repository.getDueTasks(params);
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

class SchedulePlannerTaskParams extends Equatable {
  const SchedulePlannerTaskParams({
    required this.orderId,
    required this.date,
    required this.window,
    required this.version,
  });

  final String orderId;
  final DateTime date;
  final String window;
  final int version;

  @override
  List<Object?> get props => [orderId, date, window, version];
}

class SchedulePlannerTask extends UseCase<void, SchedulePlannerTaskParams> {
  const SchedulePlannerTask(this._repository);

  final PlannerRepository _repository;

  @override
  ResultVoid call(SchedulePlannerTaskParams params) =>
      _repository.scheduleTask(
          orderId: params.orderId,
          date: params.date,
          window: params.window,
          version: params.version);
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
      required bool urgent,
      double? latitude,
      double? longitude});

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

  Future<List<PlannerDueRowEntity>> getDueTasks(int compoundId);

  Future<List<PlannerAssignableTechnicianEntity>> getAssignableTechnicians(
      int compoundId);

  Future<void> assignTechnician(
      {required String orderId,
      required int technicianProfileId,
      required int version});

  Future<void> scheduleTask(
      {required String orderId,
      required DateTime date,
      required String window,
      required int version});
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
          required bool urgent,
          double? latitude,
          double? longitude}) =>
      runAndCatchFailure(() => _remote.createPlannedTask(
          compoundId: compoundId,
          trade: trade,
          place: place,
          description: description,
          urgent: urgent,
          latitude: latitude,
          longitude: longitude));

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

  @override
  ResultFuture<List<PlannerDueRowEntity>> getDueTasks(int compoundId) =>
      runAndCatchFailure(() => _remote.getDueTasks(compoundId));

  @override
  ResultFuture<List<PlannerAssignableTechnicianEntity>> getAssignableTechnicians(
          int compoundId) =>
      runAndCatchFailure(() => _remote.getAssignableTechnicians(compoundId));

  @override
  ResultVoid assignTechnician(
          {required String orderId,
          required int technicianProfileId,
          required int version}) =>
      runAndCatchFailure(() => _remote.assignTechnician(
          orderId: orderId,
          technicianProfileId: technicianProfileId,
          version: version));

  @override
  ResultVoid scheduleTask(
          {required String orderId,
          required DateTime date,
          required String window,
          required int version}) =>
      runAndCatchFailure(() => _remote.scheduleTask(
          orderId: orderId, date: date, window: window, version: version));
}

class PlannerDecisionState extends Equatable {
  const PlannerDecisionState({this.optionIndex = 0, this.dayIndex = 1});

  final int optionIndex;
  final int dayIndex;

  @override
  List<Object?> get props => [optionIndex, dayIndex];
}

class PlannerDecisionCubit extends Cubit<PlannerDecisionState> {
  PlannerDecisionCubit() : super(const PlannerDecisionState());

  static const List<int> contractorDays = [1, 2, 3, 7];

  final TextEditingController noteController = TextEditingController();
  final TextEditingController reasonController = TextEditingController();

  DateTime get contractorDate {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day)
        .add(Duration(days: contractorDays[state.dayIndex]));
  }

  void selectOption(int index) =>
      emit(PlannerDecisionState(optionIndex: index, dayIndex: state.dayIndex));

  void selectDay(int index) =>
      emit(PlannerDecisionState(optionIndex: state.optionIndex, dayIndex: index));

  @override
  Future<void> close() {
    noteController.dispose();
    reasonController.dispose();
    return super.close();
  }
}

class PlannerNewTaskState extends Equatable {
  const PlannerNewTaskState({
    this.tradeIndex = 0,
    this.isUrgent = false,
    this.location,
  });

  final int tradeIndex;
  final bool isUrgent;
  final PickedLocation? location;

  @override
  List<Object?> get props => [tradeIndex, isUrgent, location];
}

class PlannerNewTaskCubit extends Cubit<PlannerNewTaskState> {
  PlannerNewTaskCubit() : super(const PlannerNewTaskState());

  static const List<String> tradeCodes = [
    'plumbing',
    'electricity',
    'ac',
    'cleaning',
  ];

  final TextEditingController placeController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  String get tradeCode => tradeCodes[state.tradeIndex];

  bool get isFilled =>
      placeController.text.trim().isNotEmpty &&
      descriptionController.text.trim().isNotEmpty;

  void selectTrade(int index) => emit(PlannerNewTaskState(
        tradeIndex: index,
        isUrgent: state.isUrgent,
        location: state.location,
      ));

  void setUrgent(bool isUrgent) => emit(PlannerNewTaskState(
        tradeIndex: state.tradeIndex,
        isUrgent: isUrgent,
        location: state.location,
      ));

  void setLocation(PickedLocation location) {
    placeController.text = location.label;
    emit(PlannerNewTaskState(
      tradeIndex: state.tradeIndex,
      isUrgent: state.isUrgent,
      location: location,
    ));
  }

  @override
  Future<void> close() {
    placeController.dispose();
    descriptionController.dispose();
    return super.close();
  }
}

class PlannerAppointment extends Equatable {
  const PlannerAppointment({required this.date, required this.window});

  final DateTime date;
  final String window;

  @override
  List<Object?> get props => [date, window];
}

class PlannerScheduleState extends Equatable {
  const PlannerScheduleState({this.dayIndex = 0, this.windowIndex = 0});

  final int dayIndex;
  final int windowIndex;

  @override
  List<Object?> get props => [dayIndex, windowIndex];
}

class PlannerScheduleCubit extends Cubit<PlannerScheduleState> {
  PlannerScheduleCubit({DateTime? initialDate, String? initialWindow})
      : days = _nextDays(),
        super(const PlannerScheduleState()) {
    final dayIndex = initialDate == null
        ? 0
        : days.indexWhere((day) =>
            day.year == initialDate.year &&
            day.month == initialDate.month &&
            day.day == initialDate.day);
    final windowIndex =
        initialWindow == null ? 0 : windows.indexOf(initialWindow);
    emit(PlannerScheduleState(
      dayIndex: dayIndex < 0 ? 0 : dayIndex,
      windowIndex: windowIndex < 0 ? 0 : windowIndex,
    ));
  }

  static const int dayCount = 7;
  static const List<String> windows = ['morning', 'afternoon', 'evening'];

  final List<DateTime> days;

  static List<DateTime> _nextDays() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return [for (var i = 0; i < dayCount; i++) today.add(Duration(days: i))];
  }

  PlannerAppointment get appointment => PlannerAppointment(
        date: days[state.dayIndex],
        window: windows[state.windowIndex],
      );

  void selectDay(int index) =>
      emit(PlannerScheduleState(dayIndex: index, windowIndex: state.windowIndex));

  void selectWindow(int index) =>
      emit(PlannerScheduleState(dayIndex: state.dayIndex, windowIndex: index));
}

abstract final class PlannerRoutes {
  static const String home = '/planner/home';
  static const String tasks = '/planner/tasks';
  static const String more = '/planner/more';
  static const String newTaskSegment = 'new-task';
  static const String newTask = '$home/$newTaskSegment';
  static const String notificationsSegment = 'notifications';
  static const String notifications = '$home/$notificationsSegment';
  static const String filterParam = 'filter';
  static const String dueTimesSegment = 'due-times';
  static const String dueTimes = '$more/$dueTimesSegment';
  static const String recurringSegment = 'recurring';
  static const String recurring = '$more/$recurringSegment';
  static const String idParam = 'id';
  static const String decisionSegment = 'decision/:$idParam';
  static const String taskSegment = 'task/:$idParam';

  static String decision(String id) => '$home/decision/$id';

  static String task(String id) => '$tasks/task/$id';

  static String tasksFiltered(int filterIndex) =>
      '$tasks?$filterParam=$filterIndex';

  static Widget? tabScreen(String segment, GoRouterState state) {
    switch (segment) {
      case 'home':
        return AppEnv.hasBackend
            ? const StaffPlannerHomeScreen()
            : const PlannerHomeScreen();
      case 'tasks':
        return AppEnv.hasBackend
            ? StaffPlannerTasksScreen(
                key: ValueKey(state.uri.queryParameters[filterParam]),
                initialFilterIndex: int.tryParse(
                        state.uri.queryParameters[filterParam] ?? '') ??
                    0)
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
            path: notificationsSegment,
            builder: (context, state) => AppEnv.hasBackend
                ? const StaffGateNotificationsScreen()
                : const GateNotificationsScreen(),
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
            builder: (context, state) => AppEnv.hasBackend
                ? const StaffPlannerDueScreen()
                : const PlannerDueScreen(),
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

class PlannerDecisionBody extends StatelessWidget {
  const PlannerDecisionBody({
    super.key,
    required this.title,
    required this.note,
    required this.facts,
    required this.options,
    this.onOptionChanged,
    this.details,
  });

  final String title;
  final String note;
  final List<AppInfoLineData> facts;
  final List<AppChoiceData> options;
  final ValueChanged<int>? onOptionChanged;
  final Widget? details;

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
          if (details case final widget?) ...[Gap.h16, widget],
        ],
      ),
    );
  }
}

class PlannerDecisionDetailsWidget extends StatelessWidget {
  const PlannerDecisionDetailsWidget({
    super.key,
    required this.noteLabel,
    this.noteHint,
    this.noteController,
    this.dateLabel,
    this.dateLabels = const [],
    this.dateIndex = 0,
    this.onDateChanged,
  });

  final String noteLabel;
  final String? noteHint;
  final TextEditingController? noteController;
  final String? dateLabel;
  final List<String> dateLabels;
  final int dateIndex;
  final ValueChanged<int>? onDateChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (dateLabel case final label? when dateLabels.isNotEmpty) ...[
            Text(label, style: AppTextStyles.label.tint(palette.textSecondary)),
            Gap.h8,
            AppSelectableChipWrap(
              labels: dateLabels,
              initialIndex: dateIndex,
              onSelected: onDateChanged,
              isOnCard: true,
            ),
            Gap.h16,
          ],
          AppNoteField(
            label: noteLabel,
            hint: noteHint,
            controller: noteController,
            isOnCard: true,
          ),
        ],
      ),
    );
  }
}

class PlannerDueBody extends StatelessWidget {
  const PlannerDueBody(
      {super.key,
      required this.filters,
      required this.tasks,
      this.selectedIndex = 0,
      this.onFilterSelected,
      this.onTaskPressed});

  final List<String> filters;
  final List<(PlannerTaskEntity, String)> tasks;
  final int selectedIndex;
  final ValueChanged<int>? onFilterSelected;
  final ValueChanged<PlannerTaskEntity>? onTaskPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSelectableFilterChipRow(
            labels: filters,
            initialIndex: selectedIndex,
            onSelected: onFilterSelected),
        Gap.h20,
        Padding(
          padding: AppSpace.screenHorizontal,
          child: AppSpacedColumn(
            children: [
              for (final (task, timeLeft) in tasks)
                PlannerDueRowWidget(
                  task: task,
                  timeLeft: timeLeft,
                  onPressed: onTaskPressed == null
                      ? null
                      : () => onTaskPressed!(task),
                )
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
    this.onWaitingPartPressed,
    this.onNotificationsPressed,
    this.hasUnreadNotifications = false,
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
  final VoidCallback? onWaitingPartPressed;
  final VoidCallback? onNotificationsPressed;
  final bool hasUnreadNotifications;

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
                onNotificationsPressed: onNotificationsPressed,
                hasUnreadNotifications: hasUnreadNotifications,
              ),
              Gap.h24,
              AppLimeTilePair(
                startTile: AppLimeTile(
                  number: ltrIsolate('$inProgressCount'),
                  label: LocaleKeys.plannerHomeInProgress.tr(),
                  onTap: onInProgressPressed,
                ),
                endTile: AppLimeTile(
                    number: ltrIsolate('$waitingPartCount'),
                    label: LocaleKeys.plannerHomeWaitingPart.tr(),
                    onTap: onWaitingPartPressed),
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
    this.onPlacePressed,
    this.descriptionController,
  });

  final List<String> trades;
  final int initialTradeIndex;
  final String initialPlace;
  final ValueChanged<int>? onTradeChanged;
  final ValueChanged<bool>? onUrgentChanged;
  final TextEditingController? placeController;
  final VoidCallback? onPlacePressed;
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
                  isReadOnly: onPlacePressed != null,
                  onTap: onPlacePressed,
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

class PlannerScheduleSheetWidget extends StatelessWidget {
  const PlannerScheduleSheetWidget({
    super.key,
    required this.dayLabels,
    required this.windowLabels,
    required this.dayIndex,
    required this.windowIndex,
    this.onDayChanged,
    this.onWindowChanged,
    this.onSavePressed,
  });

  final List<String> dayLabels;
  final List<String> windowLabels;
  final int dayIndex;
  final int windowIndex;
  final ValueChanged<int>? onDayChanged;
  final ValueChanged<int>? onWindowChanged;
  final VoidCallback? onSavePressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(LocaleKeys.plannerBackendAppointmentTitle.tr(),
            style: AppTextStyles.section.tint(palette.text)),
        Gap.h16,
        Text(LocaleKeys.plannerBackendChooseDay.tr(),
            style: AppTextStyles.label.tint(palette.textSecondary)),
        Gap.h8,
        AppSelectableChipWrap(
          labels: dayLabels,
          initialIndex: dayIndex,
          onSelected: onDayChanged,
          isOnCard: true,
        ),
        Gap.h16,
        Text(LocaleKeys.plannerBackendChooseWindow.tr(),
            style: AppTextStyles.label.tint(palette.textSecondary)),
        Gap.h8,
        AppSelectableChipWrap(
          labels: windowLabels,
          initialIndex: windowIndex,
          onSelected: onWindowChanged,
          isOnCard: true,
        ),
        Gap.h24,
        AppPrimaryButton(
          label: LocaleKeys.plannerBackendSaveAppointment.tr(),
          icon: AppIcons.calendar,
          onPressed: onSavePressed,
        ),
      ],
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
    this.photosLabel,
    this.onPhotosPressed,
  });

  final String workingSince;
  final String title;
  final String description;
  final List<AppInfoLineData> facts;
  final String technicianLetter;
  final String technicianName;
  final String technicianLine;
  final VoidCallback? onCallPressed;
  final String? photosLabel;
  final VoidCallback? onPhotosPressed;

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
          if (photosLabel case final label?) ...[
            Gap.h8,
            AppListRowCard(
              icon: AppIcons.images,
              title: label,
              subtitle: LocaleKeys.techTaskTapToView.tr(),
              onTap: onPhotosPressed,
            ),
          ],
        ],
      ),
    );
  }
}

class PlannerTechnicianSheetOption {
  const PlannerTechnicianSheetOption({
    required this.letter,
    required this.name,
    required this.line,
  });

  final String letter;
  final String name;
  final String line;
}

class PlannerTechnicianSheetWidget extends StatelessWidget {
  const PlannerTechnicianSheetWidget({
    super.key,
    required this.options,
    this.onSelected,
  });

  final List<PlannerTechnicianSheetOption> options;
  final ValueChanged<int>? onSelected;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(LocaleKeys.plannerBackendChooseTechnician.tr(),
            style: AppTextStyles.section.tint(palette.text)),
        Gap.h4,
        Text(
          options.isEmpty
              ? LocaleKeys.plannerBackendTechniciansEmpty.tr()
              : LocaleKeys.plannerBackendChooseTechnicianLine.tr(),
          style: AppTextStyles.secondary.tint(palette.textSecondary),
        ),
        Gap.h16,
        Flexible(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < options.length; i++)
                  AppSheetListRow(
                    letter: options[i].letter,
                    title: options[i].name,
                    subtitle: options[i].line,
                    onTap: onSelected == null ? null : () => onSelected!(i),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class PlannerTasksBody extends StatelessWidget {
  const PlannerTasksBody(
      {super.key,
      required this.filters,
      this.onFilterChanged,
      this.selectedIndex = 0,
      required this.tasks,
      this.onTaskPressed});

  final List<String> filters;
  final ValueChanged<int>? onFilterChanged;
  final int selectedIndex;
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
            labels: filters,
            initialIndex: selectedIndex,
            onSelected: onFilterChanged),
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
