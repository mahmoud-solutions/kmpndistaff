import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import '../../../core/config/app_env.dart';
import 'screens/staff_admin_operations_screens.dart';
import 'screens/staff_admin_overview_and_settings_screens.dart';
import 'screens/staff_admin_staff_screen.dart';

import 'screens/admin_add_staff_role_screen.dart';
import 'screens/admin_add_staff_screen.dart';
import 'screens/admin_attendance_screen.dart';
import 'screens/admin_audit_screen.dart';
import 'screens/admin_cover_screen.dart';
import 'screens/admin_more_screen.dart';
import 'screens/admin_overview_screen.dart';
import 'screens/admin_policy_screen.dart';
import 'screens/admin_profile_screen.dart';
import 'screens/admin_role_screen.dart';
import 'screens/admin_roles_screen.dart';
import 'screens/admin_settings_screen.dart';
import 'screens/admin_shifts_screen.dart';
import 'screens/admin_subscription_screen.dart';
import 'screens/admin_staff_screen.dart';

abstract final class AdminRoutes {
  static const String overview = '/admin/overview';
  static const String staff = '/admin/staff';
  static const String addSegment = 'add';
  static const String add = '$staff/$addSegment';
  static const String roleSegment = 'role';
  static const String addRole = '$add/$roleSegment';
  static const String idParam = 'id';
  static const String profileSegment = 'member/:$idParam';
  static const String more = '/admin/more';
  static const String shiftsSegment = 'shifts';
  static const String shifts = '$more/$shiftsSegment';
  static const String coverSegment = 'cover/:$idParam';
  static const String attendanceSegment = 'attendance';
  static const String attendance = '$more/$attendanceSegment';
  static const String rolesSegment = 'roles';
  static const String roles = '$more/$rolesSegment';
  static const String roleDetailSegment = 'role/:$idParam';
  static const String auditSegment = 'audit';
  static const String audit = '$more/$auditSegment';
  static const String settings = '/admin/settings';
  static const String policySegment = 'policy';
  static const String policy = '$settings/$policySegment';
  static const String subscriptionSegment = 'subscription';
  static const String subscription = '$settings/$subscriptionSegment';

  static String profile(String id) => '$staff/member/$id';

  static String cover(String id) => '$shifts/cover/$id';

  static String overviewCover(String id) => '$overview/cover/$id';

  static const String overviewAttendance = '$overview/$attendanceSegment';

  static String role(String id) => '$roles/role/$id';

  static Widget? tabScreen(String segment, GoRouterState state) {
    switch (segment) {
      case 'overview':
        return AppEnv.hasBackend
            ? const StaffAdminOverviewScreen()
            : const AdminOverviewScreen();
      case 'staff':
        return AppEnv.hasBackend
            ? const StaffAdminStaffScreen()
            : const AdminStaffScreen();
      case 'settings':
        return AppEnv.hasBackend
            ? const StaffAdminSettingsScreen()
            : const AdminSettingsScreen();
      case 'more':
        return const AdminMoreScreen();
    }
    return null;
  }

  static List<RouteBase> subRoutes(
      String segment, GlobalKey<NavigatorState> rootNavigatorKey) {
    return switch (segment) {
      'overview' => [
          _coverRoute(rootNavigatorKey),
          _attendanceRoute(rootNavigatorKey)
        ],
      'staff' => [
          GoRoute(
            path: addSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => const AdminAddStaffScreen(),
            routes: [
              GoRoute(
                path: roleSegment,
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) => const AdminAddStaffRoleScreen(),
              ),
            ],
          ),
          GoRoute(
            path: profileSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => AppEnv.hasBackend
                ? StaffAdminProfileScreen(memberId: _id(state))
                : AdminProfileScreen(memberId: _id(state)),
          ),
        ],
      'more' => [
          GoRoute(
            path: shiftsSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => AppEnv.hasBackend
                ? const StaffAdminShiftsScreen()
                : const AdminShiftsScreen(),
            routes: [_coverRoute(rootNavigatorKey)],
          ),
          _attendanceRoute(rootNavigatorKey),
          GoRoute(
            path: auditSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => AppEnv.hasBackend
                ? const StaffAdminAuditScreen()
                : const AdminAuditScreen(),
          ),
          GoRoute(
            path: rolesSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => AppEnv.hasBackend
                ? const StaffAdminRolesScreen()
                : const AdminRolesScreen(),
            routes: [
              GoRoute(
                path: roleDetailSegment,
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) => AppEnv.hasBackend
                    ? StaffAdminRoleScreen(roleId: _id(state))
                    : AdminRoleScreen(roleId: _id(state)),
              ),
            ],
          ),
        ],
      'settings' => [
          GoRoute(
            path: policySegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => const AdminPolicyScreen(),
          ),
          GoRoute(
            path: subscriptionSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => const AdminSubscriptionScreen(),
          ),
        ],
      _ => const [],
    };
  }

  static String _id(GoRouterState state) => state.pathParameters[idParam] ?? '';

  static GoRoute _coverRoute(GlobalKey<NavigatorState> rootNavigatorKey) =>
      GoRoute(
        path: coverSegment,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => AppEnv.hasBackend
            ? StaffAdminCoverScreen(shiftId: _id(state))
            : AdminCoverScreen(shiftId: _id(state)),
      );

  static GoRoute _attendanceRoute(GlobalKey<NavigatorState> rootNavigatorKey) =>
      GoRoute(
        path: attendanceSegment,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => AppEnv.hasBackend
            ? const StaffAdminAttendanceScreen()
            : const AdminAttendanceScreen(),
      );
}
