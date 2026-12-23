import 'package:flutter/widgets.dart';

import '../../../../../../core/extensions/context_extensions.dart';
import '../../../../../../core/theme/app_dimensions.dart';
import '../../../../../../core/theme/app_text_styles.dart';
import '../../../../../../core/widgets/app_card.dart';
import '../../../../../../core/widgets/app_icon_circle.dart';
import '../../../../../../core/widgets/app_ltr_text.dart';
import '../../../../../../core/widgets/app_pressable.dart';
import '../../../../domain/entities/announcement_backend_entities.dart';
import '../../../../helpers/announcements_helpers.dart';
import 'announcements_read_rate_bar_widget.dart';

class AnnouncementsReadRateRowWidget extends StatelessWidget {
  const AnnouncementsReadRateRowWidget({
    super.key,
    required this.row,
    required this.onPressed,
  });

  final AnnouncementRowEntity row;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppPressable(
      onTap: onPressed,
      semanticLabel: row.subject,
      builder: (context, pressed) => AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                AppIconCircle(
                    icon: getAnnouncementTypeIcon(row.typeCode), isOnCard: true),
                Gap.w12,
                Expanded(
                  child: Text(row.subject,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.labelStrong.tint(palette.text)),
                ),
                Gap.w8,
                AppLtrText(
                  getReadPercentText(
                      reads: row.readCount, recipients: row.recipientCount),
                  style: AppTextStyles.labelStrong.tint(palette.text),
                ),
              ],
            ),
            Gap.h12,
            AnnouncementsReadRateBarWidget(
                share: getReadShare(
                    reads: row.readCount, recipients: row.recipientCount)),
            Gap.h8,
            Text(
              getReadsOfTotalText(
                  reads: row.readCount, recipients: row.recipientCount),
              style: AppTextStyles.secondary.tint(palette.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
