import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../features/admin/presentation/admin_routes.dart';
import '../../features/announcements/presentation/announcements_routes.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/otp_screen.dart';
import '../../features/auth/presentation/screens/staff_sign_in_code_args.dart';
import '../../features/auth/presentation/screens/staff_sign_in_code_screen.dart';
import '../../features/auth/presentation/screens/staff_sign_in_phone_screen.dart';
import '../../features/splash/presentation/screens/splash_screen.dart';
import '../../features/design_components/presentation/screens/design_components_screen.dart';
import '../../features/desk/presentation/desk_routes.dart';
import '../../features/emergency/presentation/emergency_routes.dart';
import '../../features/facilities/presentation/facilities_routes.dart';
import '../../features/finance/presentation/finance_routes.dart';
import '../../features/followup/presentation/followup_routes.dart';
import '../../features/gate/presentation/gate_routes.dart';
import '../../features/planner/presentation/planner_routes.dart';
import '../../features/residents/presentation/residents_routes.dart';
import '../../features/role_picker/presentation/screens/role_picker_screen.dart';
import '../../features/role_placeholder/presentation/screens/role_placeholder_screen.dart';
import '../../features/security/presentation/security_routes.dart';
import '../../features/shift/presentation/screens/break_screen.dart';
import '../../features/shift/presentation/screens/shift_end_screen.dart';
import '../../features/shift/presentation/screens/shift_start_screen.dart';
import '../../features/shift/presentation/screens/staff_break_screen.dart';
import '../../features/shift/presentation/screens/staff_shift_end_screen.dart';
import '../../features/shift/presentation/screens/staff_shift_start_screen.dart';
import '../../features/tech/presentation/tech_routes.dart';
import '../config/app_env.dart';
import '../di/service_locator.dart';
import '../roles/staff_role.dart';
import 'app_routes.dart';
import 'role_shell.dart';
import 'session_refresh_listenable.dart';

GlobalKey<NavigatorState> rootNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'root');
String initialAppRoute = AppRoutes.splash;

GoRouter buildAppRouter({String? initialLocation}) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: initialLocation ?? initialAppRoute,
    // With a backend, signed-out people only see splash and sign-in.
    redirect: AppEnv.hasBackend ? _sendSignedOutStaffToSignIn : null,
    refreshListenable: AppEnv.hasBackend
        ? SessionRefreshListenable(
            serviceLocator<AuthRepository>().watchSessionChanges(),
          )
        : null,
    routes: [
      GoRoute(path: AppRoutes.splash, builder: (_, __) => const SplashScreen()),
      GoRoute(
        path: AppRoutes.signIn,
        builder: (_, __) => const StaffSignInPhoneScreen(),
      ),
      GoRoute(
        path: AppRoutes.signInCode,
        builder: (_, state) {
          final extra = state.extra;
          if (extra is StaffSignInCodeArgs) {
            return StaffSignInCodeScreen(args: extra);
          }
          final phone = state.uri.queryParameters['phone'];
          if (phone == null || phone.isEmpty) {
            return const StaffSignInPhoneScreen();
          }
          final resend =
              int.tryParse(state.uri.queryParameters['resend'] ?? '') ?? 60;
          return StaffSignInCodeScreen(
            args: StaffSignInCodeArgs(
              phone: phone,
              resendAfterSeconds: resend,
            ),
          );
        },
      ),
      GoRoute(
          path: AppRoutes.rolePicker,
          builder: (_, __) => const RolePickerScreen()),
      GoRoute(
        path: AppRoutes.login,
        builder: (_, state) => LoginScreen(
            role:
                StaffRole.fromPath(state.pathParameters[AppRoutes.roleParam])),
      ),
      GoRoute(
        path: AppRoutes.otp,
        builder: (_, state) => OtpScreen(
            role:
                StaffRole.fromPath(state.pathParameters[AppRoutes.roleParam])),
      ),
      GoRoute(
        path: AppRoutes.shiftStart,
        builder: (_, state) {
          final role =
              StaffRole.fromPath(state.pathParameters[AppRoutes.roleParam]);
          return AppEnv.hasBackend
              ? StaffShiftStartScreen(role: role)
              : ShiftStartScreen(role: role);
        },
      ),
      GoRoute(
        path: AppRoutes.shiftEnd,
        builder: (_, state) {
          final role =
              StaffRole.fromPath(state.pathParameters[AppRoutes.roleParam]);
          return AppEnv.hasBackend
              ? StaffShiftEndScreen(role: role)
              : ShiftEndScreen(role: role);
        },
      ),
      GoRoute(
        path: AppRoutes.breakTime,
        builder: (_, state) {
          final role =
              StaffRole.fromPath(state.pathParameters[AppRoutes.roleParam]);
          return AppEnv.hasBackend
              ? StaffBreakScreen(role: role)
              : BreakScreen(role: role);
        },
      ),
      GoRoute(
          path: AppRoutes.designComponents,
          builder: (_, __) => const DesignComponentsScreen()),
      for (final role in StaffRole.values) _buildRoleShellRoute(role),
    ],
    errorBuilder: (_, __) => const RolePickerScreen(),
  );
}

/// Screens anyone may see without being signed in.
const Set<String> _locationsOpenWithoutSession = {
  AppRoutes.splash,
  AppRoutes.signIn,
  AppRoutes.signInCode,
  AppRoutes.designComponents,
};

String? _sendSignedOutStaffToSignIn(BuildContext context, GoRouterState state) {
  if (serviceLocator<AuthRepository>().hasSavedSession) return null;
  return _locationsOpenWithoutSession.contains(state.matchedLocation)
      ? null
      : AppRoutes.signIn;
}

StatefulShellRoute _buildRoleShellRoute(StaffRole role) {
  return StatefulShellRoute.indexedStack(
    builder: (context, state, navigationShell) =>
        RoleShell(role: role, navigationShell: navigationShell),
    branches: [
      for (var index = 0; index < role.tabs.length; index++)
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: role.locationOf(role.tabs[index]),
              builder: (context, state) => _buildTabScreen(role, index, state),
              routes: _buildTabSubRoutes(role, index),
            ),
          ],
        ),
    ],
  );
}

Widget _buildTabScreen(StaffRole role, int index, GoRouterState state) {
  final segment = role.tabs[index].segment;
  final screen = switch (role) {
    StaffRole.gate => GateRoutes.tabScreen(segment, state),
    StaffRole.security => SecurityRoutes.tabScreen(segment, state),
    StaffRole.emergency => EmergencyRoutes.tabScreen(segment, state),
    StaffRole.tech => TechRoutes.tabScreen(segment, state),
    StaffRole.planner => PlannerRoutes.tabScreen(segment, state),
    StaffRole.followup => FollowupRoutes.tabScreen(segment, state),
    StaffRole.desk => DeskRoutes.tabScreen(segment, state),
    StaffRole.facilities => FacilitiesRoutes.tabScreen(segment, state),
    StaffRole.residents => ResidentsRoutes.tabScreen(segment, state),
    StaffRole.announcements => AnnouncementsRoutes.tabScreen(segment, state),
    StaffRole.finance => FinanceRoutes.tabScreen(segment, state),
    StaffRole.admin => AdminRoutes.tabScreen(segment, state),
  };
  if (screen != null) return screen;
  return RolePlaceholderScreen(role: role, tabIndex: index);
}

List<RouteBase> _buildTabSubRoutes(StaffRole role, int index) {
  final segment = role.tabs[index].segment;
  return switch (role) {
    StaffRole.gate => GateRoutes.subRoutes(segment, rootNavigatorKey),
    StaffRole.security => SecurityRoutes.subRoutes(segment, rootNavigatorKey),
    StaffRole.emergency => EmergencyRoutes.subRoutes(segment, rootNavigatorKey),
    StaffRole.tech => TechRoutes.subRoutes(segment, rootNavigatorKey),
    StaffRole.planner => PlannerRoutes.subRoutes(segment, rootNavigatorKey),
    StaffRole.followup => FollowupRoutes.subRoutes(segment, rootNavigatorKey),
    StaffRole.desk => DeskRoutes.subRoutes(segment, rootNavigatorKey),
    StaffRole.facilities =>
      FacilitiesRoutes.subRoutes(segment, rootNavigatorKey),
    StaffRole.residents => ResidentsRoutes.subRoutes(segment, rootNavigatorKey),
    StaffRole.announcements =>
      AnnouncementsRoutes.subRoutes(segment, rootNavigatorKey),
    StaffRole.finance => FinanceRoutes.subRoutes(segment, rootNavigatorKey),
    StaffRole.admin => AdminRoutes.subRoutes(segment, rootNavigatorKey),
  };
}
