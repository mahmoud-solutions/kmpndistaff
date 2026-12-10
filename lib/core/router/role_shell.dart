import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../roles/staff_role.dart';
import '../widgets/app_floating_tab_bar.dart';
import '../widgets/app_surface_scope.dart';
import '../widgets/app_tab_item_data.dart';

class RoleShell extends StatelessWidget {
  const RoleShell(
      {super.key, required this.role, required this.navigationShell});

  final StaffRole role;
  final StatefulNavigationShell navigationShell;

  bool get _isDarkTab =>
      navigationShell.currentIndex == 0 ||
      navigationShell.currentIndex == role.tabs.length - 1;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(child: navigationShell),
          PositionedDirectional(
            start: 0,
            end: 0,
            bottom: 0,
            child: AppSurfaceScope(
              surface: _isDarkTab ? AppSurface.dark : AppSurface.light,
              child: AppFloatingTabBar(
                items: [
                  for (final tab in role.tabs)
                    AppTabItemData(icon: tab.icon, label: tab.labelKey.tr())
                ],
                currentIndex: navigationShell.currentIndex,
                onTap: (index) => navigationShell.goBranch(index,
                    initialLocation: index == navigationShell.currentIndex),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
