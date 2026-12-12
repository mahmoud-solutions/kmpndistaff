import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import 'package:kmpndi_staff/core/helpers/helper_functions.dart';
import 'package:kmpndi_staff/core/localization/locale_keys.dart';
import 'package:kmpndi_staff/core/roles/staff_role.dart';
import 'package:kmpndi_staff/core/router/app_routes.dart';
import 'package:kmpndi_staff/core/theme/app_dimensions.dart';
import 'package:kmpndi_staff/core/theme/app_icons.dart';
import 'package:kmpndi_staff/core/widgets/app_list_row_card.dart';
import 'package:kmpndi_staff/core/widgets/app_page_header.dart';
import 'package:kmpndi_staff/core/widgets/app_scaffold.dart';
import 'package:kmpndi_staff/core/widgets/app_secondary_button.dart';
import 'package:kmpndi_staff/core/widgets/app_spaced_column.dart';
import 'package:kmpndi_staff/core/widgets/app_surface_scope.dart';
import 'package:kmpndi_staff/features/auth/presentation/navigation/staff_entry_navigation.dart';

class StaffMoreBody extends StatelessWidget {
  const StaffMoreBody(
      {super.key,
      this.onBreakPressed,
      this.onEndShiftPressed,
      this.onSignOutPressed});

  final VoidCallback? onBreakPressed;
  final VoidCallback? onEndShiftPressed;
  final VoidCallback? onSignOutPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(title: LocaleKeys.commonMore.tr()),
        Padding(
          padding: AppSpace.screenHorizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppSpacedColumn(
                children: [
                  AppListRowCard(
                    icon: AppIcons.coffee,
                    title: LocaleKeys.staffMoreBreak.tr(),
                    subtitle: LocaleKeys.staffMoreBreakLine.tr(),
                    onTap: onBreakPressed,
                  ),
                  AppListRowCard(
                    icon: AppIcons.clock4,
                    title: LocaleKeys.staffMoreEndShift.tr(),
                    subtitle: LocaleKeys.staffMoreEndShiftLine.tr(),
                    onTap: onEndShiftPressed,
                  ),
                ],
              ),
              Gap.h24,
              AppSecondaryButton(
                label: LocaleKeys.commonSignOut.tr(),
                icon: AppIcons.logOut,
                onPressed: onSignOutPressed,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class StaffMoreScreen extends StatelessWidget {
  const StaffMoreScreen({super.key, required this.role});

  final StaffRole role;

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
      surface: AppSurface.dark,
      hasTabBar: true,
      body: StaffMoreBody(
        onBreakPressed: () => context.push(AppRoutes.breakFor(role)),
        onEndShiftPressed: () => context.push(AppRoutes.shiftEndFor(role)),
        onSignOutPressed: () => _signOut(context),
      ),
    );
  }
}
