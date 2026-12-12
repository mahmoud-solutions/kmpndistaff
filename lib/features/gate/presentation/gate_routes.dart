import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/app_env.dart';
import '../../help/presentation/screens/help_screen.dart';
import '../domain/entities/gate_alert_kind.dart';
import '../domain/entities/gate_arrival_kind.dart';
import '../domain/entities/gate_home_mode.dart';
import '../domain/entities/gate_plate_result.dart';
import '../domain/entities/gate_resident_answer.dart';
import '../domain/entities/gate_scan_status.dart';
import 'screens/gate_alert_screen.dart';
import 'screens/gate_arrival_screen.dart';
import 'screens/gate_emergency_access_screen.dart';
import 'screens/gate_expected_screen.dart';
import 'screens/gate_home_screen.dart';
import 'screens/gate_inside_screen.dart';
import 'screens/gate_more_screen.dart';
import 'screens/gate_notifications_screen.dart';
import 'screens/gate_patrol_recorded_screen.dart';
import 'screens/gate_patrol_screen.dart';
import 'screens/staff_gate_patrol_screen.dart';
import 'screens/staff_gate_report_issue_screen.dart';
import 'screens/gate_plate_result_screen.dart';
import 'screens/gate_plate_screen.dart';
import 'screens/gate_refuse_reason_screen.dart';
import 'screens/gate_report_issue_screen.dart';
import 'screens/gate_resident_answer_screen.dart';
import 'screens/gate_scan_result_screen.dart';
import 'screens/gate_scanner_screen.dart';
import 'screens/gate_search_screen.dart';
import 'screens/gate_shift_log_screen.dart';
import 'screens/gate_waiting_screen.dart';
import 'screens/gate_walk_in_screen.dart';
import 'backend/gate_walkin_session.dart';
import '../domain/entities/gate_scan_outcome_entity.dart';
import 'screens/staff_gate_arrival_screen.dart';
import 'screens/staff_gate_expected_screen.dart';
import 'screens/staff_gate_inside_screen.dart';
import 'screens/staff_gate_notifications_screen.dart';
import 'screens/staff_gate_lockdown_alert_screen.dart';
import 'screens/staff_gate_patrol_recorded_screen.dart';
import 'screens/staff_gate_plate_result_screen.dart';
import 'screens/staff_gate_plate_screen.dart';
import 'screens/staff_gate_refuse_reason_screen.dart';
import 'screens/staff_gate_resident_answer_screen.dart';
import 'screens/staff_gate_scan_result_screen.dart';
import 'screens/staff_gate_scanner_screen.dart';
import 'screens/staff_gate_search_screen.dart';
import 'screens/staff_gate_shift_log_screen.dart';
import 'screens/staff_gate_waiting_screen.dart';
import 'screens/staff_gate_walk_in_screen.dart';

abstract final class GateRoutes {
  static const String home = '/gate/home';
  static const String inside = '/gate/inside';
  static const String expected = '/gate/expected';
  static const String filterQuery = 'filter';

  /// «توصيل» on the home: the expected screen showing deliveries only.
  static const String expectedDeliveries = '$expected?$filterQuery=deliveries';
  static const String shiftLog = '/gate/log';
  static const String more = '/gate/more';
  static const String scannerSegment = 'scanner';
  static const String scanner = '$home/$scannerSegment';
  static const String modeQuery = 'mode';
  static const String statusParam = 'status';
  static const String resultSegment = 'result/:$statusParam';
  static const String walkInSegment = 'walk-in';
  static const String walkIn = '$home/$walkInSegment';
  static const String refuseReasonSegment = 'refuse-reason';
  static const String refuseReason = '$home/$refuseReasonSegment';
  static const String waitingSegment = 'waiting';
  static const String waiting = '$home/$waitingSegment';
  static const String answerParam = 'answer';
  static const String residentAnswerSegment = 'resident-answer/:$answerParam';

  static const String searchSegment = 'search';
  static const String search = '$home/$searchSegment';
  static const String plateSegment = 'plate';
  static const String plate = '$home/$plateSegment';
  static const String plateResultParam = 'result';
  static const String plateResultSegment = 'plate-result/:$plateResultParam';

  static String plateResult(GatePlateResult result) =>
      '$home/plate-result/${result.pathValue}';

  static const String kindParam = 'kind';
  static const String arrivalSegment = 'arrival/:$kindParam';

  static String arrival(GateArrivalKind kind) =>
      '$expected/arrival/${kind.pathValue}';

  static const String patrolSegment = 'patrol';
  static const String patrol = '$more/$patrolSegment';
  static const String patrolRecordedSegment = 'patrol-recorded';
  static const String patrolRecorded = '$more/$patrolRecordedSegment';
  static const String reportIssueSegment = 'report';
  static const String reportIssue = '$more/$reportIssueSegment';
  static const String helpSegment = 'help';
  static const String help = '$more/$helpSegment';
  static const String alertSegment = 'alert/:$kindParam';

  static String alert(GateAlertKind kind) => '$home/alert/${kind.pathValue}';

  static const String notificationsSegment = 'notifications';
  static const String notifications = '$home/$notificationsSegment';
  static const String emergencyAccessSegment = 'emergency-access';
  static const String emergencyAccess = '$home/$emergencyAccessSegment';

  static String residentAnswer(GateResidentAnswer answer) =>
      '$home/resident-answer/${answer.pathValue}';

  static String result(GateScanStatus status) =>
      '$home/result/${status.pathValue}';

  static String homeWithMode(GateHomeMode mode) => mode == GateHomeMode.normal
      ? home
      : '$home?$modeQuery=${mode.queryValue}';

  static Widget? tabScreen(String segment, GoRouterState state) {
    switch (segment) {
      case 'home':
        return GateHomeScreen(
            mode: GateHomeMode.fromQuery(state.uri.queryParameters[modeQuery]));
      case 'inside':
        return AppEnv.hasBackend
            ? const StaffGateInsideScreen()
            : const GateInsideScreen();
      case 'expected':
        return AppEnv.hasBackend
            ? StaffGateExpectedScreen(
                initialFilter: state.uri.queryParameters[filterQuery])
            : const GateExpectedScreen();
      case 'log':
        return AppEnv.hasBackend
            ? const StaffGateShiftLogScreen()
            : const GateShiftLogScreen();
      case 'more':
        return const GateMoreScreen();
    }
    return null;
  }

  static List<RouteBase> subRoutes(
      String segment, GlobalKey<NavigatorState> rootNavigatorKey) {
    if (segment == 'expected') {
      return [
        GoRoute(
          path: arrivalSegment,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) {
            final kind =
                GateArrivalKind.fromPath(state.pathParameters[kindParam]);
            if (AppEnv.hasBackend && kind == GateArrivalKind.delivery) {
              return const StaffGateArrivalScreen();
            }
            return GateArrivalScreen(kind: kind);
          },
        ),
      ];
    }
    if (segment == 'more') {
      return [
        GoRoute(
          path: patrolSegment,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => AppEnv.hasBackend
              ? const StaffGatePatrolScreen()
              : const GatePatrolScreen(),
        ),
        GoRoute(
          path: patrolRecordedSegment,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) {
            final args = state.extra;
            if (AppEnv.hasBackend && args is StaffGatePatrolRecordedArgs) {
              return StaffGatePatrolRecordedScreen(args: args);
            }
            return const GatePatrolRecordedScreen();
          },
        ),
        GoRoute(
            path: helpSegment, builder: (context, state) => const HelpScreen()),
        GoRoute(
          path: reportIssueSegment,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => AppEnv.hasBackend
              ? const StaffGateReportIssueScreen()
              : const GateReportIssueScreen(),
        ),
      ];
    }
    if (segment != 'home') return const [];
    return [
      GoRoute(
        path: scannerSegment,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => AppEnv.hasBackend
            ? const StaffGateScannerScreen()
            : const GateScannerScreen(),
      ),
      GoRoute(
        path: resultSegment,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final outcome = state.extra;
          if (outcome is GateScanOutcomeEntity) {
            return StaffGateScanResultScreen(outcome: outcome);
          }
          return GateScanResultScreen(
              status:
                  GateScanStatus.fromPath(state.pathParameters[statusParam]));
        },
      ),
      GoRoute(
        path: refuseReasonSegment,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final outcome = state.extra;
          return outcome is GateScanOutcomeEntity
              ? StaffGateRefuseReasonScreen(outcome: outcome)
              : const GateRefuseReasonScreen();
        },
      ),
      GoRoute(
        path: waitingSegment,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final session = state.extra;
          return session is GateWalkinSession
              ? StaffGateWaitingScreen(session: session)
              : const GateWaitingScreen();
        },
      ),
      GoRoute(
        path: residentAnswerSegment,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final answer =
              GateResidentAnswer.fromPath(state.pathParameters[answerParam]);
          final session = state.extra;
          return session is GateWalkinSession
              ? StaffGateResidentAnswerScreen(answer: answer, session: session)
              : GateResidentAnswerScreen(answer: answer);
        },
      ),
      GoRoute(
          path: searchSegment,
          builder: (context, state) => AppEnv.hasBackend
              ? const StaffGateSearchScreen()
              : const GateSearchScreen()),
      GoRoute(
        path: plateSegment,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => AppEnv.hasBackend
            ? const StaffGatePlateScreen()
            : const GatePlateScreen(),
      ),
      GoRoute(
        path: plateResultSegment,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final args = state.extra;
          if (AppEnv.hasBackend && args is StaffGatePlateResultArgs) {
            return StaffGatePlateResultScreen(args: args);
          }
          return GatePlateResultScreen(
              result: GatePlateResult.fromPath(
                  state.pathParameters[plateResultParam]));
        },
      ),
      GoRoute(
        path: alertSegment,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final kind = GateAlertKind.fromPath(state.pathParameters[kindParam]);
          return AppEnv.hasBackend && kind == GateAlertKind.lockdown
              ? const StaffGateLockdownAlertScreen()
              : GateAlertScreen(kind: kind);
        },
      ),
      GoRoute(
          path: notificationsSegment,
          builder: (context, state) => AppEnv.hasBackend
              ? const StaffGateNotificationsScreen()
              : const GateNotificationsScreen()),
      GoRoute(
        path: emergencyAccessSegment,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const GateEmergencyAccessScreen(),
      ),
      GoRoute(
        path: walkInSegment,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => AppEnv.hasBackend
            ? const StaffGateWalkInScreen()
            : const GateWalkInScreen(),
      ),
    ];
  }
}
