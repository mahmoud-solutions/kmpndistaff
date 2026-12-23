import 'package:flutter/widgets.dart';

import '../../../../../core/theme/app_dimensions.dart';
import 'otp_card_widget.dart';

class OtpBody extends StatelessWidget {
  const OtpBody({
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
  final int codeLength;
  final bool isConfirming;
  final int wrongCodeCount; //
  final VoidCallback? onEditNumberPressed;
  final ValueChanged<String>? onCodeCompleted;
  final VoidCallback? onConfirmPressed;
  final VoidCallback? onResendPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: OtpCardWidget(
        phone: phone,
        resendSeconds: resendSeconds,
        codeLength: codeLength,
        isConfirming: isConfirming,
        wrongCodeCount: wrongCodeCount, //
        onEditNumberPressed: onEditNumberPressed,
        onCodeCompleted: onCodeCompleted,
        onConfirmPressed: onConfirmPressed,
        onResendPressed: onResendPressed,
      ),
    );
  }
}
