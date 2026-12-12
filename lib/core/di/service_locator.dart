import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/auth/auth_dependencies.dart';
import '../../features/shift/shift_dependencies.dart';
import '../../features/gate/gate_dependencies.dart';
import '../../features/emergency/emergency_dependencies.dart';
import '../../features/tech/tech_dependencies.dart';
import '../../features/facilities/facilities_dependencies.dart';
import '../../features/desk/desk_dependencies.dart';
import '../../features/notifications/notifications_dependencies.dart';
import '../../features/announcements/announcements_dependencies.dart';
import '../../features/followup/followup_dependencies.dart';
import '../../features/residents/residents_dependencies.dart';
import '../../features/finance/finance_dependencies.dart';
import '../../features/admin/admin_dependencies.dart';
import '../../features/security/security_dependencies.dart';
import '../../features/planner/planner_dependencies.dart';
import '../network/edge_function_client.dart';
import '../network/rpc_client.dart';
import '../network/storage_files.dart';

/// The one place objects are created. Each feature adds its own
/// `registerXxxFeature()` call here as it is wired to the backend.
final GetIt serviceLocator = GetIt.instance;

/// Call once in `main`, after `Supabase.initialize`.
void setupServiceLocator() {
  serviceLocator
    ..registerLazySingleton<SupabaseClient>(() => Supabase.instance.client)
    ..registerLazySingleton<RpcClient>(
      () => RpcClient(serviceLocator<SupabaseClient>()),
    )
    ..registerLazySingleton<EdgeFunctionClient>(
      () => EdgeFunctionClient(serviceLocator<SupabaseClient>()),
    )
    ..registerLazySingleton<StorageFiles>(
      () => StorageFiles(serviceLocator<SupabaseClient>()),
    );
  registerAuthFeature();
  registerShiftFeature();
  registerGateFeature();
  registerEmergencyFeature();
  registerTechFeature();
  registerFacilitiesFeature();
  registerDeskFeature();
  registerNotificationsFeature();
  registerAnnouncementsFeature();
  registerFollowupFeature();
  registerResidentsFeature();
  registerFinanceFeature();
  registerAdminFeature();
  registerSecurityFeature();
  registerPlannerFeature();
}
