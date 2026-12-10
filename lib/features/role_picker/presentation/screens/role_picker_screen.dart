import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/app_env.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../auth/presentation/cubit/staff_session_cubit.dart';
import '../../../auth/presentation/navigation/staff_entry_navigation.dart';
import '../widgets/role_picker/role_picker_body.dart';

/// With a backend: only the roles the server gave this staff member, and
/// picking one opens it. Without: every role, and picking one opens login.
class RolePickerScreen extends StatelessWidget {
  const RolePickerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!AppEnv.hasBackend) {
      return AppScaffold(
          body: RolePickerBody(
              onRoleSelected: (role) =>
                  context.push(AppRoutes.loginFor(role))));
    }
    return AppScaffold(
      body: RolePickerBody(
        roles: serviceLocator<StaffSessionCubit>().state.roles,
        onRoleSelected: (role) => StaffEntryNavigation.openRole(context, role),
      ),
    );
  }
}
