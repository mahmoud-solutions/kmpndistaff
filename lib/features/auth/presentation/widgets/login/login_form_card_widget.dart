import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/roles/staff_role.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_phone_field.dart';
import '../../../../../core/widgets/app_primary_button.dart';
import '../../../../../core/widgets/app_selectable_checkbox_row.dart';
import '../../../../../core/widgets/app_status_chip.dart';
import '../auth_shared/auth_card_heading_widget.dart';

class LoginFormCardWidget extends StatelessWidget {
  const LoginFormCardWidget({
    super.key,
    this.role,
    this.phoneController,
    this.isSendingCode = false,
    this.onSendCodePressed,
  });

  /// Null when signing in to the backend: a neutral staff chip is shown.
  final StaffRole? role;
  final TextEditingController? phoneController;
  final bool isSendingCode;
  final VoidCallback? onSendCodePressed;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthCardHeadingWidget(
            chip: AppStatusChip(
              icon: role?.icon ?? AppIcons.shield,
              label: role?.titleKey.tr() ?? LocaleKeys.authStaffChip.tr(),
            ),
            title: LocaleKeys.authLoginHeading.tr(),
            line: LocaleKeys.authLoginLine.tr(),
          ),
          Gap.h20,
          AppPhoneField(
            controller: phoneController,
            label: LocaleKeys.authPhoneLabel.tr(),
            hint: '1055128840',
            helper: LocaleKeys.authPhoneHelper.tr(),
          ),
          Gap.h8,
          AppSelectableCheckboxRow(
              label: LocaleKeys.authRememberMe.tr(), initialValue: true),
          Gap.h20,
          AppPrimaryButton(
              label: LocaleKeys.authSendCode.tr(),
              icon: AppIcons.send,
              isLoading: isSendingCode,
              onPressed: onSendCodePressed),
        ],
      ),
    );
  }
}
