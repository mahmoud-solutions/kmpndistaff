import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_page_header.dart';
import '../../../../../core/widgets/app_secondary_button.dart';
import '../../../../../core/widgets/app_spaced_column.dart';

class PlannerMoreBody extends StatelessWidget {
  const PlannerMoreBody(
      {super.key,
      this.onDueTimesPressed,
      this.onRecurringPressed,
      this.onSignOutPressed});

  final VoidCallback? onDueTimesPressed;
  final VoidCallback? onRecurringPressed;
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
                      icon: AppIcons.clockAlert,
                      title: LocaleKeys.plannerDueTitle.tr(),
                      onTap: onDueTimesPressed),
                  AppListRowCard(
                    icon: AppIcons.calendarClock,
                    title: LocaleKeys.plannerRecurringTitle.tr(),
                    onTap: onRecurringPressed,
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
