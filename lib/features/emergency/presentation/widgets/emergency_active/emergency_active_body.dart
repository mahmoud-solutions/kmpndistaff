import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_info_line_data.dart';
import '../../../../../core/widgets/app_info_list.dart';
import '../emergency_shared/emergency_call_row_widget.dart';
import '../emergency_shared/emergency_takeover_header_widget.dart';

class EmergencyActiveBody extends StatelessWidget {
  const EmergencyActiveBody({
    super.key,
    required this.timeLabel,
    required this.title,
    required this.facts,
    required this.pendingGateName,
    required this.pendingOfficerName,
    this.onPendingCallPressed,
  });

  final String timeLabel;
  final String title;
  final List<AppInfoLineData> facts;
  final String pendingGateName;
  final String pendingOfficerName;
  final VoidCallback? onPendingCallPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
          AppSpace.s16, AppSizes.backRowTop, AppSpace.s16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EmergencyTakeoverHeaderWidget(
            timeLabel: timeLabel,
            icon: AppIcons.flame,
            title: title,
            line: LocaleKeys.emergencyActiveLockdown.tr(),
          ),
          Gap.h24,
          AppCard(child: AppInfoList(lines: facts)),
          if (pendingGateName.isNotEmpty) ...[
            Gap.h12,
            EmergencyCallRowWidget(
              icon: AppIcons.doorClosed,
              title: LocaleKeys.emergencyActiveNotReceived
                  .tr(namedArgs: {'gate': pendingGateName}),
              line: pendingOfficerName,
              onCallPressed: onPendingCallPressed,
            ),
          ],
        ],
      ),
    );
  }
}
