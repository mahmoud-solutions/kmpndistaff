import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/helpers/helper_functions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_text_link.dart';

class OtpPhoneRowWidget extends StatelessWidget {
  const OtpPhoneRowWidget({super.key, required this.phone, this.onEditPressed});

  final String phone;
  final VoidCallback? onEditPressed;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(formatPhoneEnding(phone),
              style: AppTextStyles.rowTitle.tint(context.palette.text)),
        ),
        Gap.w12,
        AppTextLink(
            label: LocaleKeys.authEditNumber.tr(), onPressed: onEditPressed),
      ],
    );
  }
}
