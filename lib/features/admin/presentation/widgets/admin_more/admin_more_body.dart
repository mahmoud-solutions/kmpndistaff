import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_page_header.dart';
import '../../../../../core/widgets/app_secondary_button.dart';
import '../../../../../core/widgets/app_spaced_column.dart';

class AdminMoreBody extends StatelessWidget {
  const AdminMoreBody({
    super.key,
    required this.rolesCount,
    this.onShiftsPressed,
    this.onAttendancePressed,
    this.onRolesPressed,
    this.onAuditPressed,
    this.onSignOutPressed,
  });

  final int rolesCount;
  final VoidCallback? onShiftsPressed;
  final VoidCallback? onAttendancePressed;
  final VoidCallback? onRolesPressed;
  final VoidCallback? onAuditPressed;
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
                    icon: AppIcons.calendarClock,
                    title: LocaleKeys.adminMoreShifts.tr(),
                    subtitle: LocaleKeys.adminMoreShiftsLine.tr(),
                    onTap: onShiftsPressed,
                  ),
                  AppListRowCard(
                    icon: AppIcons.userCheck,
                    title: LocaleKeys.adminMoreAttendance.tr(),
                    subtitle: LocaleKeys.adminMoreAttendanceLine.tr(),
                    onTap: onAttendancePressed,
                  ),
                  AppListRowCard(
                    icon: AppIcons.shield,
                    title: LocaleKeys.adminMoreRoles.tr(),
                    subtitle: LocaleKeys.adminMoreRolesLine
                        .tr(namedArgs: {'count': '$rolesCount'}),
                    onTap: onRolesPressed,
                  ),
                  AppListRowCard(
                    icon: AppIcons.scrollText,
                    title: LocaleKeys.adminMoreAudit.tr(),
                    subtitle: LocaleKeys.adminMoreAuditLine.tr(),
                    onTap: onAuditPressed,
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
