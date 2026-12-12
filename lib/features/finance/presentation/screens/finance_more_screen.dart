import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_surface_scope.dart';
import '../../../auth/presentation/navigation/staff_entry_navigation.dart';
import '../finance_routes.dart';
import '../widgets/finance_more/finance_more_body.dart';

class FinanceMoreScreen extends StatelessWidget {
  const FinanceMoreScreen({super.key});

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
      body: FinanceMoreBody(
        newDisputes: 3,
        overdueUnits: 31,
        onDisputesPressed: () => context.push(FinanceRoutes.disputes),
        onOverduePressed: () => context.push(FinanceRoutes.overdue),
        onReportsPressed: () => context.push(FinanceRoutes.reports),
        onSignOutPressed: () => _signOut(context),
      ),
    );
  }
}
