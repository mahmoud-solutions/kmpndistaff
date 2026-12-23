import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_text_styles.dart';

class SplashBrandWidget extends StatelessWidget {
  const SplashBrandWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Text(LocaleKeys.authWordmark.tr(), //
        textAlign: TextAlign.center, //
        style: AppTextStyles.countdown.tint(AppColors.white)); //
  }
}
