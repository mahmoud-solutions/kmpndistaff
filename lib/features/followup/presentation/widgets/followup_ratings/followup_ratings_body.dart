import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_page_header.dart';
import '../../../../../core/widgets/app_selectable_filter_chip_row.dart';
import '../../../../../core/widgets/app_spaced_column.dart';
import '../../../../../core/widgets/app_status_chip.dart';
import '../../../domain/entities/followup_rating_entity.dart';

class FollowupRatingsBody extends StatelessWidget {
  const FollowupRatingsBody(
      {super.key,
      required this.filters,
      required this.ratings,
      this.onRatingPressed,
      this.initialFilterIndex = 0,
      this.onFilterSelected});

  final List<String> filters;
  final List<FollowupRatingEntity> ratings;
  final ValueChanged<FollowupRatingEntity>? onRatingPressed;
  final int initialFilterIndex;
  final ValueChanged<int>? onFilterSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(
            title: LocaleKeys.followupRatingsTitle.tr(),
            subtitle: LocaleKeys.followupRatingsSubtitle.tr()),
        AppSelectableFilterChipRow(
            labels: filters,
            initialIndex: initialFilterIndex,
            onSelected: onFilterSelected),
        Gap.h20,
        Padding(
          padding: AppSpace.screenHorizontal,
          child: AppSpacedColumn(
            children: [
              for (final rating in ratings)
                AppListRowCard(
                  icon: rating.icon,
                  title: rating.title,
                  subtitle: rating.technicianName,
                  trailing: AppStatusChip(
                    icon: AppIcons.star,
                    label: LocaleKeys.followupRatingsScore
                        .tr(namedArgs: {'score': '${rating.score}'}),
                  ),
                  onTap: onRatingPressed == null
                      ? null
                      : () => onRatingPressed!(rating),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
