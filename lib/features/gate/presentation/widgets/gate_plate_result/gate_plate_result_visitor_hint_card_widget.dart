import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_dark_card.dart';
import '../../../../../core/widgets/app_icon_circle.dart';

class GatePlateResultVisitorHintCardWidget extends StatelessWidget {
  const GatePlateResultVisitorHintCardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return AppDarkCard(
      child: Builder(
        builder: (context) => Row(
          children: [
            const AppIconCircle(icon: AppIcons.info),
            Gap.w12,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    LocaleKeys.gatePlateVisitorHintTitle.tr(),
                    style: AppTextStyles.rowTitle.tint(context.palette.text),
                  ),
                  Text(
                    LocaleKeys.gatePlateVisitorHintLine.tr(),
                    style: AppTextStyles.secondary
                        .tint(context.palette.textSecondary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
