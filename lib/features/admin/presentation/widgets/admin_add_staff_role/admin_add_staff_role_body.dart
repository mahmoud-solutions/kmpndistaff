import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_summary_card.dart';
import '../../../../../core/widgets/app_text_field.dart';

class AdminAddStaffRoleBody extends StatelessWidget {
  const AdminAddStaffRoleBody(
      {super.key,
      required this.name,
      required this.role,
      required this.placeShift});

  final String name;
  final String role;
  final String placeShift;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSummaryCard(
              title: name, line: LocaleKeys.adminAddStaffRegistered.tr()),
          Gap.h12,
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                    label: LocaleKeys.adminAddStaffRole.tr(),
                    icon: AppIcons.briefcase,
                    initialValue: role),
                Gap.h16,
                AppTextField(
                  label: LocaleKeys.adminAddStaffPlaceShift.tr(),
                  icon: AppIcons.mapPin,
                  initialValue: placeShift,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
