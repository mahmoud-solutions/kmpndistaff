import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../../core/extensions/context_extensions.dart';
import '../../../../../../core/helpers/helper_functions.dart';
import '../../../../../../core/localization/locale_keys.dart';
import '../../../../../../core/theme/app_dimensions.dart';
import '../../../../../../core/theme/app_text_styles.dart';
import '../../../../../../core/widgets/app_card.dart';
import '../../../../../../core/widgets/app_ltr_text.dart';
import '../../../../helpers/announcements_helpers.dart';
import 'announcements_read_rate_bar_widget.dart';

class AnnouncementsReadRateSummaryWidget extends StatelessWidget {
  const AnnouncementsReadRateSummaryWidget({
    super.key,
    required this.reads,
    required this.recipients,
  });

  final int reads;
  final int recipients;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppLtrText(
            getReadPercentText(reads: reads, recipients: recipients),
            style: AppTextStyles.display.tint(palette.text),
          ),
          Text(
            LocaleKeys.announcementsReadRateSummary.tr(namedArgs: {
              'read': ltrIsolate('$reads'),
              'total': ltrIsolate('$recipients'),
            }),
            style: AppTextStyles.body.tint(palette.textSecondary),
          ),
          Gap.h12,
          AnnouncementsReadRateBarWidget(
              share: getReadShare(reads: reads, recipients: recipients)),
          Gap.h8,
          Text(LocaleKeys.announcementsReadRateLine.tr(),
              style: AppTextStyles.secondary.tint(palette.textSecondary)),
        ],
      ),
    );
  }
}
