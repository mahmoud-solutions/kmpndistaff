import 'package:flutter/widgets.dart';

import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_info_line_data.dart';
import '../../../../../core/widgets/app_info_list.dart';
import '../../../domain/entities/emergency_contact_entity.dart';
import '../emergency_shared/emergency_call_row_widget.dart';
import '../emergency_shared/emergency_takeover_header_widget.dart';

class EmergencySosBody extends StatelessWidget {
  const EmergencySosBody({
    super.key,
    required this.timeLabel,
    required this.title,
    required this.line,
    required this.facts,
    required this.contacts,
    this.onContactPressed,
  });

  final String timeLabel;
  final String title;
  final String line;
  final List<AppInfoLineData> facts;
  final List<EmergencyContactEntity> contacts;
  final ValueChanged<EmergencyContactEntity>? onContactPressed;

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
              icon: AppIcons.heartPulse,
              title: title,
              line: line),
          Gap.h24,
          AppCard(child: AppInfoList(lines: facts)),
          for (final contact in contacts) ...[
            Gap.h8,
            EmergencyCallRowWidget(
              icon: contact.icon,
              title: contact.title,
              line: contact.number,
              onCallPressed: onContactPressed == null
                  ? null
                  : () => onContactPressed!(contact),
            ),
          ],
        ],
      ),
    );
  }
}
