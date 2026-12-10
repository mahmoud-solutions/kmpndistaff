import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_page_header.dart';
import '../../../../../core/widgets/app_secondary_button.dart';
import '../../../../../core/widgets/app_spaced_column.dart';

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
