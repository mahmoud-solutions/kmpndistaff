import '../../../../core/result/result.dart';
import '../entities/planner_backend_entities.dart';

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
