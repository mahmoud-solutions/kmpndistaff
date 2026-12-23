import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../../core/extensions/context_extensions.dart';
import '../../../../../../core/localization/locale_keys.dart';
import '../../../../../../core/theme/app_dimensions.dart';
import '../../../../../../core/theme/app_icons.dart';
import '../../../../../../core/theme/app_text_styles.dart';
import '../../../../../../core/widgets/app_card.dart';
import '../../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../../core/widgets/app_spaced_column.dart';
import '../../../../domain/entities/announcement_detail_entity.dart';
import '../../../../helpers/announcements_helpers.dart';

class AnnouncementsDetailReadsWidget extends StatelessWidget {
  const AnnouncementsDetailReadsWidget({super.key, required this.detail});

  final AnnouncementDetailEntity detail;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final languageCode = context.locale.languageCode;
    if (!getIsAnnouncementPublished(detail)) {
      return AppListRowCard(
        icon: AppIcons.users,
        title: LocaleKeys.announcementsDetailWillReach.tr(
            namedArgs: {'count': '${detail.recipientCount}'}),
        showsChevron: false,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(getAnnouncementReadsText(detail),
                  style: AppTextStyles.labelStrong.tint(palette.text)),
              Gap.h8,
              ClipRRect(
                borderRadius: AppRadii.pillAll,
                child: SizedBox(
                  height: AppSpace.s8,
                  child: Stack(
                    children: [
                      Positioned.fill(child: ColoredBox(color: palette.circle)),
                      FractionallySizedBox(
                        alignment: AlignmentDirectional.centerStart,
                        widthFactor: getAnnouncementReadShare(detail),
                        child: ColoredBox(color: palette.selected),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Gap.h12,
        if (detail.readers.isEmpty)
          AppListRowCard(
            icon: AppIcons.eye,
            title: LocaleKeys.announcementsDetailNoReaders.tr(),
            showsChevron: false,
          )
        else
          AppSpacedColumn(
            children: [
              for (final reader in detail.readers)
                AppListRowCard(
                  icon: AppIcons.user,
                  title: getAnnouncementReaderName(reader, languageCode),
                  subtitle: reader.readAt == null
                      ? null
                      : getAnnouncementMomentText(reader.readAt!, languageCode),
                  showsChevron: false,
                ),
            ],
          ),
      ],
    );
  }
}
