import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/di/service_locator.dart';
import '../../core/network/edge_function_client.dart';
import '../../core/network/rpc_client.dart';

import 'data/datasources/auth_remote_data_source.dart';
import 'data/datasources/staff_access_remote_data_source.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'data/repositories/staff_access_repository_impl.dart';
import 'domain/repositories/auth_repository.dart';
import 'domain/repositories/staff_access_repository.dart';
import 'domain/usecases/get_my_capabilities.dart';
import 'domain/usecases/load_my_staff_access.dart';
import 'domain/usecases/send_staff_sign_in_code.dart';
import 'domain/usecases/sign_out_staff.dart';
import 'domain/usecases/verify_staff_sign_in_code.dart';
import 'presentation/cubit/otp_verification_cubit.dart';
import 'presentation/cubit/phone_sign_in_cubit.dart';
import 'presentation/cubit/staff_session_cubit.dart';

/// Everything the Auth feature needs, created on first use.
void registerAuthFeature() {
  serviceLocator
    // data
    ..registerLazySingleton<AuthRemoteDataSource>(
      () => AuthRemoteDataSourceImpl(
        serviceLocator<EdgeFunctionClient>(),
        serviceLocator<SupabaseClient>(),
      ),
    )
    ..registerLazySingleton<StaffAccessRemoteDataSource>(
      () => StaffAccessRemoteDataSourceImpl(serviceLocator<RpcClient>()),
    )
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(serviceLocator<AuthRemoteDataSource>()),
    )
    ..registerLazySingleton<StaffAccessRepository>(
      () => StaffAccessRepositoryImpl(
        serviceLocator<StaffAccessRemoteDataSource>(),
      ),
    )
    // domain
    ..registerLazySingleton(
      () => SendStaffSignInCode(serviceLocator<AuthRepository>()),
    )
    ..registerLazySingleton(
      () => VerifyStaffSignInCode(serviceLocator<AuthRepository>()),
    )
    ..registerLazySingleton(
      () => SignOutStaff(serviceLocator<AuthRepository>()),
    )
    ..registerLazySingleton(
      () => LoadMyStaffAccess(serviceLocator<StaffAccessRepository>()),
    )
    ..registerLazySingleton(
      () => GetMyCapabilities(serviceLocator<StaffAccessRepository>()),
    )
    // presentation: one cubit per screen, one session for the whole app
    ..registerFactory(
      () => PhoneSignInCubit(serviceLocator<SendStaffSignInCode>()),
    )
    ..registerFactory(
      () => OtpVerificationCubit(
        serviceLocator<VerifyStaffSignInCode>(),
        serviceLocator<SendStaffSignInCode>(),
      ),
    )
    ..registerLazySingleton(
      () => StaffSessionCubit(
        serviceLocator<LoadMyStaffAccess>(),
        serviceLocator<GetMyCapabilities>(),
        serviceLocator<SignOutStaff>(),
      ),
    );
}
