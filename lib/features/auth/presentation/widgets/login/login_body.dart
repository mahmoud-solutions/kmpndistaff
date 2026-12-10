import 'package:flutter/widgets.dart';

import '../../../../../core/roles/staff_role.dart';
import '../../../../../core/theme/app_dimensions.dart';
import 'login_footer_widget.dart';
import 'login_form_card_widget.dart';

class LoginBody extends StatelessWidget {
  const LoginBody({
    super.key,
    this.role,
    this.phoneController,
    this.isSendingCode = false,
    this.onSendCodePressed,
    this.onFaceIdPressed,
  });

  /// Null when signing in to the backend: the server decides the role.
  final StaffRole? role;
  final TextEditingController? phoneController;
  final bool isSendingCode;
  final VoidCallback? onSendCodePressed;

  /// The Face ID button is hidden when this is null.
  final VoidCallback? onFaceIdPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LoginFormCardWidget(
            role: role,
            phoneController: phoneController,
            isSendingCode: isSendingCode,
            onSendCodePressed: onSendCodePressed,
          ),
          Gap.h12,
          LoginFooterWidget(onFaceIdPressed: onFaceIdPressed),
        ],
      ),
    );
  }
}
