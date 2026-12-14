import '../../core/di/service_locator.dart';
import '../../core/network/rpc_client.dart';
import 'data/datasources/planner_remote_data_source.dart';
import 'data/datasources/planner_remote_data_source_impl.dart';
import 'data/repositories/planner_repository_impl.dart';
import 'domain/repositories/planner_repository.dart';
import 'domain/usecases/get_planner_summary.dart';
import 'domain/usecases/get_planner_tasks.dart';
import 'domain/usecases/get_planner_due_tasks.dart';
import 'domain/usecases/get_technicians_on_shift.dart';
import 'domain/usecases/create_planned_task.dart';
import 'domain/usecases/close_planner_order.dart';
import 'domain/usecases/send_another_technician.dart';
import 'domain/usecases/get_order_version.dart';
import 'domain/usecases/get_recurring_tasks.dart';
import 'domain/usecases/set_recurring_task_active.dart';
import 'domain/usecases/get_planner_task_detail.dart';
import 'domain/usecases/assign_planner_contractor.dart';
import 'domain/usecases/complete_planner_contractor.dart';
import 'domain/usecases/get_assignable_technicians.dart';
import 'domain/usecases/assign_planner_technician.dart';
import 'domain/usecases/schedule_planner_task.dart';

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
