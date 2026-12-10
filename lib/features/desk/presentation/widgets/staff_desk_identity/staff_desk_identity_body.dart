import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_dark_info_card.dart';
import '../../../../../core/widgets/app_text_field.dart';

class StaffDeskIdentityBody extends StatelessWidget {
  const StaffDeskIdentityBody({
    super.key,
    required this.residentController,
    required this.last4Controller,
    required this.birthYearController,
    required this.onPickResidentPressed,
    this.isMatched,
  });

  final TextEditingController residentController;
  final TextEditingController last4Controller;
  final TextEditingController birthYearController;
  final VoidCallback onPickResidentPressed;
  final bool? isMatched;

  @override
  Widget build(BuildContext context) {
    final matched = isMatched;
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  controller: residentController,
                  label: LocaleKeys.deskNewParcelResidentOrUnit.tr(),
                  hint: LocaleKeys.deskBackendChooseResident.tr(),
                  icon: AppIcons.user,
                  isReadOnly: true,
                  onTap: onPickResidentPressed,
                ),
                Gap.h16,
                AppTextField(
                  controller: last4Controller,
                  label: LocaleKeys.deskBackendIdentityLast4Label.tr(),
                  hint: LocaleKeys.deskBackendIdentityLast4Hint.tr(),
                  icon: AppIcons.idCard,
                  keyboardType: TextInputType.number,
                  isLeftToRight: true,
                ),
                Gap.h16,
                AppTextField(
                  controller: birthYearController,
                  label: LocaleKeys.deskBackendIdentityBirthYearLabel.tr(),
                  hint: LocaleKeys.deskBackendIdentityBirthYearHint.tr(),
                  icon: AppIcons.calendar,
                  keyboardType: TextInputType.number,
                  isLeftToRight: true,
                ),
              ],
            ),
          ),
          if (matched != null) ...[
            Gap.h12,
            AppDarkInfoCard(
              icon: matched ? AppIcons.circleCheck : AppIcons.x,
              title: matched
                  ? LocaleKeys.deskBackendIdentityMatched.tr()
                  : LocaleKeys.deskBackendIdentityNotMatched.tr(),
              line: matched
                  ? LocaleKeys.deskBackendIdentityMatchedLine.tr()
                  : LocaleKeys.deskBackendIdentityNotMatchedLine.tr(),
            ),
          ],
        ],
      ),
    );
  }
}
