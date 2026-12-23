import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../../core/extensions/context_extensions.dart';
import '../../../../../../core/localization/locale_keys.dart';
import '../../../../../../core/network/storage_files.dart';
import '../../../../../../core/theme/app_dimensions.dart';
import '../../../../../../core/theme/app_icons.dart';
import '../../../../../../core/theme/app_text_styles.dart';
import '../../../../../../core/widgets/app_card.dart';
import '../../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../../core/widgets/app_section_header.dart';
import '../../../../../../core/widgets/app_spaced_column.dart';
import '../../../../../../core/widgets/app_status_chip.dart';
import '../../../../../../core/widgets/app_storage_photo.dart';
import '../../../../domain/entities/announcement_detail_entity.dart';
import '../../../../helpers/announcements_helpers.dart';
import 'announcements_detail_reads_widget.dart';

class AnnouncementsDetailContentWidget extends StatelessWidget {
  const AnnouncementsDetailContentWidget({super.key, required this.detail});

  final AnnouncementDetailEntity detail;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final languageCode = context.locale.languageCode;
    final body = getAnnouncementBody(detail, languageCode);
    final coverPath = detail.coverPath;
    final momentLabel = getIsAnnouncementPublished(detail)
        ? LocaleKeys.announcementsDetailPublishedAt.tr()
        : LocaleKeys.announcementsDetailScheduledFor.tr();
    final moment = detail.publishedAt ?? detail.sendAt ?? detail.createdAt;
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: AppSpace.s8,
                  runSpacing: AppSpace.s8,
                  children: [
                    AppStatusChip(
                      icon: getAnnouncementTypeIcon(detail.typeCode),
                      label: getAnnouncementTypeText(detail.typeCode),
                    ),
                    AppStatusChip(
                      icon: AppIcons.circleDot,
                      label: getAnnouncementStatusText(detail.status),
                    ),
                  ],
                ),
                Gap.h12,
                Text(getAnnouncementSubject(detail, languageCode),
                    style: AppTextStyles.navTitle.tint(palette.text)),
                if (body.isNotEmpty) ...[
                  Gap.h8,
                  Text(body, style: AppTextStyles.body.tint(palette.text)),
                ],
              ],
            ),
          ),
          if (coverPath != null && coverPath.isNotEmpty) ...[
            Gap.h12,
            AppStoragePhoto(
              bucket: StorageFiles.announcements,
              path: coverPath,
              semanticLabel: getAnnouncementSubject(detail, languageCode),
            ),
          ],
          Gap.h12,
          AppSpacedColumn(
            children: [
              AppListRowCard(
                icon: getAudienceKindIcon(detail.audienceKind),
                title: LocaleKeys.announcementsDetailAudience.tr(),
                subtitle: getAnnouncementAudienceText(detail, languageCode),
                showsChevron: false,
              ),
              if (moment != null)
                AppListRowCard(
                  icon: AppIcons.clock,
                  title: momentLabel,
                  subtitle: getAnnouncementMomentText(moment, languageCode),
                  showsChevron: false,
                ),
            ],
          ),
          AppSectionHeader(title: LocaleKeys.announcementsDetailReads.tr()),
          AnnouncementsDetailReadsWidget(detail: detail),
          Gap.h24,
        ],
      ),
    );
  }
}
