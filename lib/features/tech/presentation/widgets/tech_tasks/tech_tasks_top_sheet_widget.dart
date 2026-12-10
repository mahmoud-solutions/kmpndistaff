import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/helpers/helper_functions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_dot_pill_button.dart';
import '../../../../../core/widgets/app_home_header.dart';
import '../../../../../core/widgets/app_lime_tile.dart';
import '../../../../../core/widgets/app_lime_tile_pair.dart';
import '../../../../../core/widgets/app_top_sheet.dart';

class TechTasksTopSheetWidget extends StatelessWidget {
  const TechTasksTopSheetWidget({
    super.key,
    required this.staffName,
    required this.postLine,
    required this.todayCount,
    required this.doneCount,
    this.onAvailabilityPressed,
    this.onTodayLongPressed,
    this.onDoneLongPressed,
  });

  final String staffName;
  final String postLine;
  final int todayCount;
  final int doneCount;
  final VoidCallback? onAvailabilityPressed;
  final VoidCallback? onTodayLongPressed;
  final VoidCallback? onDoneLongPressed;

  @override
  Widget build(BuildContext context) {
    return AppTopSheet(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppHomeHeader(
            letter: firstLetter(staffName),
            greeting: LocaleKeys.commonGoodMorning
                .tr(namedArgs: {'name': staffName.split(' ').first}),
            line: postLine,
            trailingAction: AppDotPillButton(
              label: LocaleKeys.techHomeAvailable.tr(),
              onPressed: onAvailabilityPressed,
            ),
          ),
          Gap.h24,
          AppLimeTilePair(
            startTile: GestureDetector(
              onLongPress: onTodayLongPressed,
              child: AppLimeTile(
                  number: '$todayCount',
                  label: LocaleKeys.techHomeTodayTasks.tr()),
            ),
            endTile: GestureDetector(
              onLongPress: onDoneLongPressed,
              child: AppLimeTile(
                  number: '$doneCount', label: LocaleKeys.techHomeDone.tr()),
            ),
          ),
        ],
      ),
    );
  }
}
