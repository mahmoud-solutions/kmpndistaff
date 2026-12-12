import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import '../../../core/config/app_env.dart';
import 'screens/staff_security_camera_report_screens.dart';
import 'screens/staff_security_gates_screen.dart';
import 'screens/staff_security_incident_screens.dart';
import 'screens/staff_security_patrol_screens.dart';
import 'screens/staff_security_screens.dart';

import '../../../core/roles/staff_role.dart';
import '../../staff_more/presentation/screens/staff_more_screen.dart';
import 'screens/security_camera_live_screen.dart';
import 'screens/security_cameras_screen.dart';
import 'screens/security_gates_screen.dart';
import 'screens/security_guard_screen.dart';
import 'screens/security_guards_screen.dart';
import 'screens/security_handovers_screen.dart';
import 'screens/security_home_screen.dart';
import 'screens/security_incident_screen.dart';
import 'screens/security_incidents_screen.dart';
import 'screens/security_new_incident_screen.dart';
import 'screens/security_patrol_screen.dart';
import 'screens/security_patrols_screen.dart';
import 'screens/security_recording_request_screen.dart';
import 'screens/security_report_screen.dart';

abstract final class SecurityRoutes {
  static const String home = '/security/home';
  static const String incidents = '/security/incidents';
  static const String patrols = '/security/patrols';
  static const String guards = '/security/guards';
  static const String gatesSegment = 'gates';
  static const String gates = '$home/$gatesSegment';
  static const String guardSegment = 'guard/:$idParam';
  static const String camerasSegment = 'cameras';
  static const String cameras = '$home/$camerasSegment';
  static const String cameraLiveSegment = 'camera/:$idParam';
  static const String recordingSegment = 'recording';
  static const String recordingRequest = '$home/$recordingSegment';
  static const String handoversSegment = 'handovers';
  static const String handovers = '$home/$handoversSegment';
  static const String reportSegment = 'report';
  static const String report = '$home/$reportSegment';

  static String cameraLive(String id) => '$home/camera/$id';
  static const String idParam = 'id';
  static const String incidentSegment = 'incident/:$idParam';

  static const String newIncidentSegment = 'new';
  static const String newIncident = '$incidents/$newIncidentSegment';
  static const String patrolSegment = 'patrol/:$idParam';

  static String patrol(String id) => '$patrols/patrol/$id';

  static String guard(String id) => '$guards/guard/$id';

  static String guardPatrol(String id) => '$guards/patrol/$id';

  static String homeIncident(String id) => '$home/incident/$id';

  static String incident(String id) => '$incidents/incident/$id';

  static Widget? tabScreen(String segment, GoRouterState state) {
    switch (segment) {
      case 'more':
        return const StaffMoreScreen(role: StaffRole.security);
      case 'home':
        return AppEnv.hasBackend
            ? const StaffSecurityHomeScreen()
            : const SecurityHomeScreen();
      case 'incidents':
        return AppEnv.hasBackend
            ? const StaffSecurityIncidentsScreen()
            : const SecurityIncidentsScreen();
      case 'patrols':
        return AppEnv.hasBackend
            ? const StaffSecurityPatrolsScreen()
            : const SecurityPatrolsScreen();
      case 'guards':
        return AppEnv.hasBackend
            ? const StaffSecurityGuardsScreen()
            : const SecurityGuardsScreen();
    }
    return null;
  }

  static List<RouteBase> subRoutes(
      String segment, GlobalKey<NavigatorState> rootNavigatorKey) {
    if (segment == 'guards') {
      return [
        GoRoute(
          path: guardSegment,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) =>
              SecurityGuardScreen(guardId: state.pathParameters[idParam] ?? ''),
        ),
        GoRoute(
          path: patrolSegment,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => AppEnv.hasBackend
              ? StaffSecurityPatrolScreen(
                  patrolId: state.pathParameters[idParam] ?? '')
              : SecurityPatrolScreen(
                  patrolId: state.pathParameters[idParam] ?? ''),
        ),
      ];
    }
    if (segment == 'patrols') {
      return [
        GoRoute(
          path: patrolSegment,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => AppEnv.hasBackend
              ? StaffSecurityPatrolScreen(
                  patrolId: state.pathParameters[idParam] ?? '')
              : SecurityPatrolScreen(
                  patrolId: state.pathParameters[idParam] ?? ''),
        ),
      ];
    }
    if (segment != 'home' && segment != 'incidents') return const [];
    return [
      if (segment == 'home')
        GoRoute(
          path: gatesSegment,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => AppEnv.hasBackend
              ? const StaffSecurityGatesScreen()
              : const SecurityGatesScreen(),
        ),
      if (segment == 'home')
        GoRoute(
          path: camerasSegment,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => AppEnv.hasBackend
              ? const StaffSecurityCamerasScreen()
              : const SecurityCamerasScreen(),
        ),
      if (segment == 'home')
        GoRoute(
          path: cameraLiveSegment,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => SecurityCameraLiveScreen(
              cameraId: state.pathParameters[idParam] ?? ''),
        ),
      if (segment == 'home')
        GoRoute(
          path: recordingSegment,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => const SecurityRecordingRequestScreen(),
        ),
      if (segment == 'home')
        GoRoute(
          path: handoversSegment,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => AppEnv.hasBackend
              ? const StaffSecurityHandoversScreen()
              : const SecurityHandoversScreen(),
        ),
      if (segment == 'home')
        GoRoute(
          path: reportSegment,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => AppEnv.hasBackend
              ? const StaffSecurityReportScreen()
              : const SecurityReportScreen(),
        ),
      if (segment == 'incidents')
        GoRoute(
          path: newIncidentSegment,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => AppEnv.hasBackend
              ? const StaffSecurityNewIncidentScreen()
              : const SecurityNewIncidentScreen(),
        ),
      GoRoute(
        path: incidentSegment,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => AppEnv.hasBackend
            ? StaffSecurityIncidentScreen(
                incidentId: state.pathParameters[idParam] ?? '')
            : SecurityIncidentScreen(
                incidentId: state.pathParameters[idParam] ?? ''),
      ),
    ];
  }
}
