import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/helpers/helper_functions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_dark_card.dart';
import '../../../../../core/widgets/app_status_chip.dart';

class SecurityHandoversSummaryCardWidget extends StatelessWidget {
  const SecurityHandoversSummaryCardWidget({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return AppDarkCard(
      child: Builder(
        builder: (context) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppStatusChip(
                icon: AppIcons.calendar, label: LocaleKeys.commonToday.tr()),
            Gap.h12,
            Text(
              LocaleKeys.securityHandoversCount
                  .tr(namedArgs: {'count': ltrIsolate('$count')}),
              style: AppTextStyles.bigNumber.tint(context.palette.text),
            ),
            Gap.h4,
            Text(
              LocaleKeys.securityHandoversUnreadLine.tr(),
              style: AppTextStyles.body.tint(context.palette.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
