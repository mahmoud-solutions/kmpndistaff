import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_primary_button.dart';
import '../../../../../core/widgets/app_secondary_button.dart';
import '../../../../../core/widgets/app_section_header.dart';
import '../../../../../core/widgets/app_small_pill_button.dart';
import '../../../../../core/widgets/app_status_chip.dart';

class DesignComponentsButtonsSectionWidget extends StatelessWidget {
  const DesignComponentsButtonsSectionWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(title: LocaleKeys.componentsButtons.tr()),
        AppPrimaryButton(
            label: LocaleKeys.componentsPrimary.tr(),
            icon: AppIcons.logIn,
            onPressed: () {}),
        Gap.h8,
        AppSecondaryButton(
            label: LocaleKeys.componentsSecondary.tr(),
            icon: AppIcons.x,
            onPressed: () {}),
        Gap.h8,
        AppPrimaryButton(
            label: LocaleKeys.componentsDisabled.tr(), icon: AppIcons.check),
        Gap.h8,
        Wrap(
          spacing: AppSpace.s8,
          runSpacing: AppSpace.s8,
          children: [
            AppSmallPillButton(
                label: LocaleKeys.commonCall.tr(),
                icon: AppIcons.phone,
                onPressed: () {}),
            AppSmallPillButton(
              label: LocaleKeys.commonView.tr(),
              icon: AppIcons.eye,
              isFilled: false,
              onPressed: () {},
            ),
            AppStatusChip(
                icon: AppIcons.clockAlert, label: LocaleKeys.commonLate.tr()),
          ],
        ),
      ],
    );
  }
}
