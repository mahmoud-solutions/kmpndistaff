import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/helpers/helper_functions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_home_header.dart';
import '../../../../../core/widgets/app_lime_tile.dart';
import '../../../../../core/widgets/app_lime_tile_pair.dart';
import '../../../../../core/widgets/app_top_sheet.dart';

class SecurityHomeTopSheetWidget extends StatelessWidget {
  const SecurityHomeTopSheetWidget({
    super.key,
    required this.staffName,
    required this.roleName,
    required this.postName,
    required this.openIncidentsCount,
    required this.patrolDoneCount,
    required this.patrolTotalCount,
    this.onOpenIncidentsPressed,
    this.onPatrolPressed,
  });

  final String staffName;
  final String roleName;
  final String postName;
  final int openIncidentsCount;
  final int patrolDoneCount;
  final int patrolTotalCount;
  final VoidCallback? onOpenIncidentsPressed;
  final VoidCallback? onPatrolPressed;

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
              number: '$openIncidentsCount',
              label: LocaleKeys.securityHomeOpenIncidents.tr(),
              onTap: onOpenIncidentsPressed,
            ),
            endTile: AppLimeTile(
              number: LocaleKeys.commonProgress.tr(
                namedArgs: {
                  'done': ltrIsolate('$patrolDoneCount'),
                  'total': ltrIsolate('$patrolTotalCount')
                },
              ),
              label: LocaleKeys.securityHomeNightPatrol.tr(),
              onTap: onPatrolPressed,
            ),
          ),
        ],
      ),
    );
  }
}
