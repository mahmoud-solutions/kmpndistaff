import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/helpers/helper_functions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_home_header.dart';
import '../../../../../core/widgets/app_lime_tile.dart';
import '../../../../../core/widgets/app_lime_tile_pair.dart';
import '../../../../../core/widgets/app_spaced_column.dart';
import '../../../../../core/widgets/app_top_sheet.dart';
import '../../../domain/entities/residents_inbox_category_entity.dart'; //
import 'residents_inbox_category_tile_widget.dart'; //

class ResidentsInboxBody extends StatelessWidget {
  const ResidentsInboxBody({
    super.key,
    required this.staffName,
    required this.roleLine,
    required this.toReviewCount,
    required this.openComplaintsCount,
    required this.categories, //
    this.onToReviewPressed,
    this.onOpenComplaintsPressed,
    this.onCategoryPressed, //
    this.onNotificationsPressed, //
    this.hasUnreadNotifications = false, //
  });

  final String staffName;
  final String roleLine;
  final int toReviewCount;
  final int openComplaintsCount;
  final List<ResidentsInboxCategoryEntity> categories; //
  final VoidCallback? onToReviewPressed;
  final VoidCallback? onOpenComplaintsPressed;
  final ValueChanged<ResidentsInboxCategoryEntity>? onCategoryPressed; //
  final VoidCallback? onNotificationsPressed; //
  final bool hasUnreadNotifications; //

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
                onNotificationsPressed: onNotificationsPressed, //
                hasUnreadNotifications: hasUnreadNotifications, //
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
        Gap.h16, //
        Padding( //
          padding: AppSpace.screenHorizontal, //
          child: AppSpacedColumn( //
            children: [ //
              for (var index = 0; index < categories.length; index += 2) //
                Row( //
                  crossAxisAlignment: CrossAxisAlignment.start, //
                  children: [ //
                    for (final category in categories.skip(index).take(2)) ...[ //
                      if (category != categories[index]) Gap.w8, //
                      Expanded( //
                        child: ResidentsInboxCategoryTileWidget( //
                          category: category, //
                          onPressed: onCategoryPressed == null //
                              ? null //
                              : () => onCategoryPressed!(category), //
                        ), //
                      ), //
                    ], //
                  ], //
                ), //
            ], //
          ), //
        ), //
      ],
    );
  }
}
