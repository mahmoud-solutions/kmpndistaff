import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_countdown_chip.dart';
import '../../../../../core/widgets/app_otp_field.dart';
import '../../../../../core/widgets/app_primary_button.dart';
import '../auth_shared/auth_card_heading_widget.dart';
import 'otp_phone_row_widget.dart';
import 'otp_resend_link_widget.dart';

class OtpCardWidget extends StatelessWidget {
  const OtpCardWidget({
    super.key,
    required this.phone,
    required this.resendSeconds,
    this.codeLength = 4,
    this.isConfirming = false,
    this.wrongCodeCount = 0, //
    this.onEditNumberPressed,
    this.onCodeCompleted,
    this.onConfirmPressed,
    this.onResendPressed,
  });

  final String phone;
  final int resendSeconds;

  /// The backend sends 6-digit codes; the design sample shows 4.
  final int codeLength;
  final bool isConfirming;
  final int wrongCodeCount; //
  final VoidCallback? onEditNumberPressed;
  final ValueChanged<String>? onCodeCompleted;
  final VoidCallback? onConfirmPressed;
  final VoidCallback? onResendPressed;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthCardHeadingWidget(
            chip: AppCountdownChip(initialSeconds: resendSeconds),
            title: LocaleKeys.authOtpHeading.tr(),
            line: LocaleKeys.authOtpSentTo.tr(),
          ),
          OtpPhoneRowWidget(phone: phone, onEditPressed: onEditNumberPressed),
          Gap.h20,
          AppOtpField( //
            key: ValueKey(wrongCodeCount), //
            length: codeLength, //
            onCompleted: onCodeCompleted, //
          ), //
          Gap.h16,
          Text(
            LocaleKeys.authOtpAutoFill.tr(),
            style: AppTextStyles.secondary.tint(context.palette.textSecondary),
          ),
          Gap.h4,
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OtpResendLinkWidget(
              seconds: resendSeconds,
              onResendPressed: onResendPressed,
            ),
          ),
          Gap.h20,
          AppPrimaryButton(
              label: LocaleKeys.authConfirmCode.tr(),
              icon: AppIcons.check,
              isLoading: isConfirming,
              onPressed: onConfirmPressed),
        ],
      ),
    );
  }
}
