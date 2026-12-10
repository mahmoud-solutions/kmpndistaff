import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/app_env.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/roles/staff_role.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/app_messages.dart';
import '../../domain/repositories/auth_repository.dart';
import '../cubit/staff_session_cubit.dart';
import '../cubit/staff_session_state.dart';
import 'staff_entry_routes.dart';

/// The way in and out of the app once it talks to the backend:
/// splash → (saved session?) → roles from the server → role.
abstract final class StaffEntryNavigation {
  static StaffSessionCubit get _session => serviceLocator<StaffSessionCubit>();

  /// With a saved session the staff member skips the sign-in screens.
  static Future<void> continueAfterSplash(BuildContext context) async {
    if (!serviceLocator<AuthRepository>().hasSavedSession) {
      context.go(AppRoutes.signIn);
      return;
    }
    await continueAfterSignIn(context);
  }

  /// Loads the roles from the server and opens the right screen.
  static Future<void> continueAfterSignIn(BuildContext context) async {
    final state = await _session.loadMyStaffAccess();
    if (!context.mounted) return;
    final failure = state.failure;
    if (state.status == StaffSessionStatus.ready) {
      context.go(locationAfterStaffAccessLoaded(state.roles));
      return;
    }
    if (failure != null) context.showFailureMessage(failure);
    // Not staff, or suspended: the session is useless, so end it.
    if (failure is ForbiddenFailure) await _session.signOutAndClearSession();
    if (context.mounted) context.go(AppRoutes.signIn);
  }

  /// From the role picker.
  static void openRole(BuildContext context, StaffRole role) {
    _session.selectRole(role);
    context.go(locationToOpenRole(role));
  }

  /// After "Sign out" is confirmed on any More screen. Without a backend
  /// the design build keeps going back to the role picker.
  static Future<void> signOutAndLeave(BuildContext context) async {
    if (!AppEnv.hasBackend) {
      context.go(AppRoutes.rolePicker);
      return;
    }
    await _session.signOutAndClearSession();
    if (context.mounted) context.go(AppRoutes.signIn);
  }
}
