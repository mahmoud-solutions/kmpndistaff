import '../../../../core/result/result.dart';
import '../../domain/entities/planner_backend_entities.dart';
import '../../domain/repositories/planner_repository.dart';
import '../datasources/planner_remote_data_source.dart';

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
