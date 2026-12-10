import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_secondary_button.dart';

class LoginFooterWidget extends StatelessWidget {
  const LoginFooterWidget({super.key, this.onFaceIdPressed});

  /// The button is hidden when null (the backend has no Face ID sign-in).
  final VoidCallback? onFaceIdPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (onFaceIdPressed != null) ...[
          AppSecondaryButton(
              label: LocaleKeys.authFaceId.tr(),
              icon: AppIcons.scanFace,
              onPressed: onFaceIdPressed),
          Gap.h24,
        ],
        Text(
          LocaleKeys.authNoSignup.tr(),
          textAlign: TextAlign.center,
          style: AppTextStyles.secondary.tint(context.palette.textSecondary),
        ),
      ],
    );
  }
}
