import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_section_header.dart';
import '../../../../../core/widgets/app_selectable_toggle_row.dart';
import '../../../../../core/widgets/app_selection_card.dart';
import '../../../../../core/widgets/app_text_field.dart';

class DesignComponentsInputsSectionWidget extends StatelessWidget {
  const DesignComponentsInputsSectionWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(title: LocaleKeys.componentsInputs.tr()),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                label: LocaleKeys.componentsFieldLabel.tr(),
                icon: AppIcons.user,
                hint: LocaleKeys.componentsFieldHint.tr(),
              ),
              Gap.h16,
              AppTextField(
                label: LocaleKeys.componentsPhoneLabel.tr(),
                icon: AppIcons.phone,
                isLeftToRight: true,
                error: LocaleKeys.validationPhoneInvalid.tr(),
              ),
              Gap.h8,
              AppSelectableToggleRow(
                title: LocaleKeys.componentsToggleTitle.tr(),
                line: LocaleKeys.componentsToggleLine.tr(),
                initialValue: true,
              ),
            ],
          ),
        ),
        Gap.h12,
        AppSelectionCard(
            icon: AppIcons.circleCheck,
            title: LocaleKeys.componentsSolved.tr(),
            isSelected: true),
        Gap.h8,
        AppSelectionCard(
            icon: AppIcons.circleX,
            title: LocaleKeys.componentsNotSolved.tr(),
            isSelected: false),
      ],
    );
  }
}
