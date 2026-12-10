import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/helpers/helper_functions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_home_header.dart';
import '../../../../../core/widgets/app_lime_tile.dart';
import '../../../../../core/widgets/app_lime_tile_pair.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_row_time_trailing.dart';
import '../../../../../core/widgets/app_section_header.dart';
import '../../../../../core/widgets/app_spaced_column.dart';
import '../../../../../core/widgets/app_top_sheet.dart';
import '../../../domain/entities/residents_inbox_item_entity.dart';

class ResidentsInboxBody extends StatelessWidget {
  const ResidentsInboxBody({
    super.key,
    required this.staffName,
    required this.roleLine,
    required this.toReviewCount,
    required this.openComplaintsCount,
    required this.items,
    this.onToReviewPressed,
    this.onOpenComplaintsPressed,
    this.onItemPressed,
  });

  final String staffName;
  final String roleLine;
  final int toReviewCount;
  final int openComplaintsCount;
  final List<ResidentsInboxItemEntity> items;
  final VoidCallback? onToReviewPressed;
  final VoidCallback? onOpenComplaintsPressed;
  final ValueChanged<ResidentsInboxItemEntity>? onItemPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTopSheet(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppHomeHeader(
                letter: firstLetter(staffName),
                greeting: LocaleKeys.commonGoodMorning
                    .tr(namedArgs: {'name': staffName.split(' ').first}),
                line: roleLine,
                onNotificationsPressed: () {},
              ),
              Gap.h24,
              AppLimeTilePair(
                startTile: AppLimeTile(
                  number: '$toReviewCount',
                  label: LocaleKeys.residentsInboxToReview.tr(),
                  onTap: onToReviewPressed,
                ),
                endTile: AppLimeTile(
                  number: '$openComplaintsCount',
                  label: LocaleKeys.residentsInboxOpenComplaints.tr(),
                  onTap: onOpenComplaintsPressed,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: AppSpace.screenHorizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppSectionHeader(
                  title: LocaleKeys.residentsInboxNeedsDecision.tr()),
              AppSpacedColumn(
                children: [
                  for (final item in items)
                    AppListRowCard(
                      icon: item.icon,
                      title: item.title,
                      subtitle: item.line,
                      trailing: AppRowTimeTrailing(time: item.time),
                      onTap: onItemPressed == null
                          ? null
                          : () => onItemPressed!(item),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
