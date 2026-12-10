import 'package:flutter/widgets.dart';

import '../../../../core/roles/staff_role.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_surface_scope.dart';
import '../widgets/role_placeholder/role_placeholder_body.dart';

class RolePlaceholderScreen extends StatelessWidget {
  const RolePlaceholderScreen(
      {super.key, required this.role, required this.tabIndex});

  final StaffRole role;
  final int tabIndex;

  bool get _isDarkTab => tabIndex == 0 || tabIndex == role.tabs.length - 1;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      surface: _isDarkTab ? AppSurface.dark : AppSurface.light,
      hasTabBar: true,
      body: RolePlaceholderBody(role: role, tabIndex: tabIndex),
    );
  }
}
