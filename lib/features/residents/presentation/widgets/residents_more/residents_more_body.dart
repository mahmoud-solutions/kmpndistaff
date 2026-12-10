import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_page_header.dart';
import '../../../../../core/widgets/app_secondary_button.dart';
import '../../../../../core/widgets/app_spaced_column.dart';

class ResidentsMoreBody extends StatelessWidget {
  const ResidentsMoreBody(
      {super.key,
      this.onCardsPressed,
      this.onVisitorRulesPressed,
      this.onSignOutPressed});

  final VoidCallback? onCardsPressed;
  final VoidCallback? onVisitorRulesPressed;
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
                    icon: AppIcons.creditCard,
                    title: LocaleKeys.residentsMoreCards.tr(),
                    onTap: onCardsPressed,
                  ),
                  AppListRowCard(
                    icon: AppIcons.users,
                    title: LocaleKeys.residentsMoreVisitorRules.tr(),
                    onTap: onVisitorRulesPressed,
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
