import '../../core/di/service_locator.dart';
import '../../core/network/rpc_client.dart';
import '../../core/network/storage_files.dart';
import '../auth/presentation/cubit/staff_session_cubit.dart';
import 'data/datasources/shift_local_data_source.dart';
import 'data/datasources/shift_remote_data_source.dart';
import 'data/repositories/shift_repository_impl.dart';
import 'domain/repositories/shift_repository.dart';
import 'domain/usecases/end_my_break.dart';
import 'domain/usecases/end_my_shift.dart';
import 'domain/usecases/get_my_current_shift.dart';
import 'domain/usecases/get_my_running_break.dart';
import 'domain/usecases/start_my_break.dart';
import 'domain/usecases/start_my_shift.dart';
import 'presentation/cubit/my_shift_cubit.dart';

/// Everything the Shift feature needs, created on first use. Call after
/// registerAuthFeature (the shift belongs to the signed-in session).
void registerShiftFeature() {
  serviceLocator
    // data
    ..registerLazySingleton<ShiftRemoteDataSource>(
      () => ShiftRemoteDataSourceImpl(
        serviceLocator<RpcClient>(),
        serviceLocator<StorageFiles>(),
      ),
    )
    ..registerLazySingleton<ShiftLocalDataSource>(ShiftLocalDataSourceImpl.new)
    ..registerLazySingleton<ShiftRepository>(
      () => ShiftRepositoryImpl(
        serviceLocator<ShiftRemoteDataSource>(),
        serviceLocator<ShiftLocalDataSource>(),
      ),
    )
    // domain
    ..registerLazySingleton(
      () => GetMyCurrentShift(serviceLocator<ShiftRepository>()),
    )
    ..registerLazySingleton(
      () => GetMyRunningBreak(serviceLocator<ShiftRepository>()),
    )
    ..registerLazySingleton(
      () => StartMyShift(serviceLocator<ShiftRepository>()),
    )
    ..registerLazySingleton(
      () => StartMyBreak(serviceLocator<ShiftRepository>()),
    )
    ..registerLazySingleton(() => EndMyBreak(serviceLocator<ShiftRepository>()))
    ..registerLazySingleton(() => EndMyShift(serviceLocator<ShiftRepository>()))
    // presentation: one shift for the whole app
    ..registerLazySingleton(
      () => MyShiftCubit(
        serviceLocator<StaffSessionCubit>(),
        serviceLocator<GetMyCurrentShift>(),
        serviceLocator<GetMyRunningBreak>(),
        serviceLocator<StartMyShift>(),
        serviceLocator<StartMyBreak>(),
        serviceLocator<EndMyBreak>(),
        serviceLocator<EndMyShift>(),
      ),
    );
}
