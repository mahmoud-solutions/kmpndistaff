import '../../core/di/service_locator.dart';
import '../../core/network/rpc_client.dart';
import '../../core/network/storage_files.dart';
import 'data/datasources/tech_remote_data_source.dart';
import 'data/datasources/tech_remote_data_source_impl.dart';
import 'data/repositories/tech_repository_impl.dart';
import 'domain/repositories/tech_repository.dart';
import 'domain/usecases/get_my_tasks.dart';
import 'domain/usecases/get_tech_task.dart';
import 'domain/usecases/set_work_order_on_the_way.dart';
import 'domain/usecases/start_work_order.dart';
import 'domain/usecases/wait_for_work_order_part.dart';
import 'domain/usecases/mark_work_order_part_arrived.dart';
import 'domain/usecases/finish_work_order.dart';
import 'domain/usecases/mark_work_order_resident_absent.dart';
import 'domain/usecases/report_fault.dart';
import 'domain/usecases/set_cleaning_item.dart';
import 'domain/usecases/finish_cleaning_round.dart';
import 'domain/usecases/mark_parcel_picked_up.dart';
import 'presentation/cubit/tech_refresh_cubit.dart';

/// Everything the Tech feature needs, created on first use.
void registerTechFeature() {
  serviceLocator
    ..registerLazySingleton<TechRemoteDataSource>(
      () => TechRemoteDataSourceImpl(
        serviceLocator<RpcClient>(),
        serviceLocator<StorageFiles>(),
      ),
    )
    ..registerLazySingleton<TechRepository>(
      () => TechRepositoryImpl(serviceLocator<TechRemoteDataSource>()),
    )
    ..registerLazySingleton(() => GetMyTasks(serviceLocator<TechRepository>()))
    ..registerLazySingleton(() => GetTechTask(serviceLocator<TechRepository>()))
    ..registerLazySingleton(
        () => SetWorkOrderOnTheWay(serviceLocator<TechRepository>()))
    ..registerLazySingleton(
        () => StartWorkOrder(serviceLocator<TechRepository>()))
    ..registerLazySingleton(
        () => WaitForWorkOrderPart(serviceLocator<TechRepository>()))
    ..registerLazySingleton(
        () => MarkWorkOrderPartArrived(serviceLocator<TechRepository>()))
    ..registerLazySingleton(
        () => FinishWorkOrder(serviceLocator<TechRepository>()))
    ..registerLazySingleton(
        () => MarkWorkOrderResidentAbsent(serviceLocator<TechRepository>()))
    ..registerLazySingleton(() => ReportFault(serviceLocator<TechRepository>()))
    ..registerLazySingleton(
        () => SetCleaningItem(serviceLocator<TechRepository>()))
    ..registerLazySingleton(
        () => FinishCleaningRound(serviceLocator<TechRepository>()))
    ..registerLazySingleton(
        () => MarkParcelPickedUp(serviceLocator<TechRepository>()))
    ..registerLazySingleton(TechRefreshCubit.new);
}
