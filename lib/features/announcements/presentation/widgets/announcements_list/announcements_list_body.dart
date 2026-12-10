import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_page_header.dart';
import '../../../../../core/widgets/app_selectable_filter_chip_row.dart';
import '../../../../../core/widgets/app_spaced_column.dart';
import '../../../domain/entities/announcements_post_entity.dart';

class AnnouncementsListBody extends StatelessWidget {
  const AnnouncementsListBody(
      {super.key,
      required this.filters,
      required this.posts,
      this.onPostPressed,
      this.initialFilterIndex = 0,
      this.onFilterSelected});

  final List<String> filters;
  final List<AnnouncementsPostEntity> posts;
  final ValueChanged<AnnouncementsPostEntity>? onPostPressed;
  final int initialFilterIndex;
  final ValueChanged<int>? onFilterSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(
            title: LocaleKeys.announcementsListTitle.tr(),
            subtitle: LocaleKeys.announcementsListSubtitle.tr()),
        AppSelectableFilterChipRow(
            labels: filters,
            initialIndex: initialFilterIndex,
            onSelected: onFilterSelected),
        Gap.h20,
        Padding(
          padding: AppSpace.screenHorizontal,
          child: AppSpacedColumn(
            children: [
              for (final post in posts)
                AppListRowCard(
                  icon: post.icon,
                  title: post.title,
                  subtitle: post.line,
                  onTap:
                      onPostPressed == null ? null : () => onPostPressed!(post),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
