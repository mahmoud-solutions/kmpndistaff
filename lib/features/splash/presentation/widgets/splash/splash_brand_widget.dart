import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_brand_mark.dart';

class SplashBrandWidget extends StatelessWidget {
  const SplashBrandWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const AppBrandMark(),
        Gap.h16,
        Text(LocaleKeys.authWordmark.tr(),
            style: AppTextStyles.display.tint(AppColors.white)),
        Gap.h4,
        Text(LocaleKeys.authTagline.tr(),
            style: AppTextStyles.body.tint(AppColors.grey400)),
      ],
    );
  }
}
