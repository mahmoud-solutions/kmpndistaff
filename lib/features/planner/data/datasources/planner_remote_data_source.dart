import '../../domain/entities/planner_backend_entities.dart';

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
