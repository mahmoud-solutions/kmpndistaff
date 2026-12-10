import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_page_header.dart';
import '../../../../../core/widgets/app_secondary_button.dart';
import '../../../../../core/widgets/app_spaced_column.dart';

class FinanceMoreBody extends StatelessWidget {
  const FinanceMoreBody({
    super.key,
    required this.newDisputes,
    required this.overdueUnits,
    this.onDisputesPressed,
    this.onOverduePressed,
    this.onReportsPressed,
    this.onSignOutPressed,
  });

  final int newDisputes;
  final int overdueUnits;
  final VoidCallback? onDisputesPressed;
  final VoidCallback? onOverduePressed;
  final VoidCallback? onReportsPressed;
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
                    icon: AppIcons.messageSquareWarning,
                    title: LocaleKeys.financeMoreDisputes.tr(),
                    subtitle: LocaleKeys.financeMoreDisputesLine
                        .tr(namedArgs: {'count': '$newDisputes'}),
                    onTap: onDisputesPressed,
                  ),
                  AppListRowCard(
                    icon: AppIcons.clockAlert,
                    title: LocaleKeys.financeMoreOverdue.tr(),
                    subtitle: LocaleKeys.financeMoreOverdueLine
                        .tr(namedArgs: {'count': '$overdueUnits'}),
                    onTap: onOverduePressed,
                  ),
                  AppListRowCard(
                    icon: AppIcons.chartColumn,
                    title: LocaleKeys.financeMoreReports.tr(),
                    subtitle: LocaleKeys.financeMoreReportsLine.tr(),
                    onTap: onReportsPressed,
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
