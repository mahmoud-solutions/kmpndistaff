import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import '../../../core/config/app_env.dart';
import '../domain/entities/sos_case_entity.dart';
import 'screens/staff_emergency_active_screen.dart';
import 'screens/staff_emergency_cases_screen.dart';
import 'screens/staff_emergency_declare_screen.dart';
import 'screens/staff_emergency_home_screen.dart';
import 'screens/staff_emergency_log_screen.dart';
import 'screens/staff_emergency_sos_screen.dart';

import '../../../core/roles/staff_role.dart';
import '../../staff_more/presentation/screens/staff_more_screen.dart';
import 'screens/emergency_active_screen.dart';
import 'screens/emergency_cases_screen.dart';
import 'screens/emergency_declare_screen.dart';
import 'screens/emergency_home_screen.dart';
import 'screens/emergency_log_screen.dart';
import 'screens/emergency_sos_screen.dart';

abstract final class EmergencyRoutes {
  static const String home = '/emergency/home';
  static const String cases = '/emergency/cases';
  static const String sosSegment = 'sos';
  static const String declareSegment = 'declare';
  static const String activeSegment = 'active';
  static const String sos = '$home/$sosSegment';
  static const String declare = '$home/$declareSegment';
  static const String active = '$home/$activeSegment';
  static const String casesSos = '$cases/$sosSegment';
  static const String casesActive = '$cases/$activeSegment';

  static Widget? tabScreen(String segment, GoRouterState state) {
    switch (segment) {
      case 'more':
        return const StaffMoreScreen(role: StaffRole.emergency);
      case 'home':
        return AppEnv.hasBackend
            ? const StaffEmergencyHomeScreen()
            : const EmergencyHomeScreen();
      case 'cases':
        return AppEnv.hasBackend
            ? const StaffEmergencyCasesScreen()
            : const EmergencyCasesScreen();
      case 'log':
        return AppEnv.hasBackend
            ? const StaffEmergencyLogScreen()
            : const EmergencyLogScreen();
    }
    return null;
  }

  static List<RouteBase> subRoutes(
      String segment, GlobalKey<NavigatorState> rootNavigatorKey) {
    if (segment != 'home' && segment != 'cases') return const [];
    return [
      GoRoute(
        path: sosSegment,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final sos = state.extra;
          return sos is SosCaseEntity
              ? StaffEmergencySosScreen(sos: sos)
              : const EmergencySosScreen();
        },
      ),
      GoRoute(
        path: activeSegment,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => AppEnv.hasBackend
            ? const StaffEmergencyActiveScreen()
            : const EmergencyActiveScreen(),
      ),
      if (segment == 'home')
        GoRoute(
          path: declareSegment,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => AppEnv.hasBackend
              ? const StaffEmergencyDeclareScreen()
              : const EmergencyDeclareScreen(),
        ),
    ];
  }
}
