import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_surface_scope.dart';
import '../../../auth/presentation/navigation/staff_entry_navigation.dart';
import '../planner_routes.dart';
import '../widgets/planner_more/planner_more_body.dart';

class PlannerMoreScreen extends StatelessWidget {
  const PlannerMoreScreen({super.key});

  Future<void> _signOut(BuildContext context) async {
    final isConfirmed = await showAppConfirmSheet(
      context,
      icon: AppIcons.logOut,
      title: LocaleKeys.commonSignOutTitle.tr(),
      message: LocaleKeys.commonSignOutLine.tr(),
      confirmLabel: LocaleKeys.commonSignOut.tr(),
      confirmIcon: AppIcons.logOut,
    );
    if (isConfirmed && context.mounted) {
      await StaffEntryNavigation.signOutAndLeave(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      surface: AppSurface.light,
      hasTabBar: true,
      body: PlannerMoreBody(
        onDueTimesPressed: () => context.push(PlannerRoutes.dueTimes),
        onRecurringPressed: () => context.push(PlannerRoutes.recurring),
        onSignOutPressed: () => _signOut(context),
      ),
    );
  }
}
