import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/helpers/helper_functions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_section_header.dart';

class DesignComponentsTypographySectionWidget extends StatelessWidget {
  const DesignComponentsTypographySectionWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(title: LocaleKeys.componentsTypography.tr()),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(LocaleKeys.componentsSampleDisplay.tr(),
                  style: AppTextStyles.display.tint(palette.text)),
              Text(LocaleKeys.componentsSampleSection.tr(),
                  style: AppTextStyles.section.tint(palette.text)),
              Text(LocaleKeys.componentsSampleBody.tr(),
                  style: AppTextStyles.body.tint(palette.text)),
              Text(
                LocaleKeys.componentsSampleSecondary.tr(),
                style: AppTextStyles.secondary.tint(palette.textSecondary),
              ),
              Text(formatMoney(4800),
                  style: AppTextStyles.body.tint(palette.text)),
              Text(formatTimeRange('06:00', '14:00'),
                  style: AppTextStyles.body.tint(palette.text)),
              Text(formatPhoneEnding('01012345640'),
                  style: AppTextStyles.body.tint(palette.text)),
            ],
          ),
        ),
      ],
    );
  }
}
