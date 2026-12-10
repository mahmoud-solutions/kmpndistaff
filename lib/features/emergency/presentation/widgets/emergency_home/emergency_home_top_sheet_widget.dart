import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/helpers/helper_functions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_home_header.dart';
import '../../../../../core/widgets/app_lime_tile.dart';
import '../../../../../core/widgets/app_lime_tile_pair.dart';
import '../../../../../core/widgets/app_top_sheet.dart';

class EmergencyHomeTopSheetWidget extends StatelessWidget {
  const EmergencyHomeTopSheetWidget({
    super.key,
    required this.staffName,
    required this.roleName,
    required this.postName,
    required this.openCasesCount,
    required this.yesterdayCasesCount,
    this.onOpenCasesPressed,
  });

  final String staffName;
  final String roleName;
  final String postName;
  final int openCasesCount;
  final int yesterdayCasesCount;
  final VoidCallback? onOpenCasesPressed;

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
            line: LocaleKeys.commonRoleLine
                .tr(namedArgs: {'role': roleName, 'post': postName}),
            hasUnreadNotifications: true,
            onNotificationsPressed: () {},
          ),
          Gap.h24,
          AppLimeTilePair(
            startTile: AppLimeTile(
              number: '$openCasesCount',
              label: LocaleKeys.emergencyHomeOpenCase.tr(),
              onTap: onOpenCasesPressed,
            ),
            endTile: AppLimeTile(
                number: '$yesterdayCasesCount',
                label: LocaleKeys.emergencyHomeYesterdayCase.tr()),
          ),
        ],
      ),
    );
  }
}
