import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_choice_data.dart';
import '../../../../../core/widgets/app_choice_list.dart';
import '../../../../../core/widgets/app_section_header.dart';
import 'security_recording_period_card_widget.dart';

class SecurityRecordingBody extends StatelessWidget {
  const SecurityRecordingBody({
    super.key,
    required this.cameraName,
    required this.fromTime,
    required this.toTime,
    required this.incidents,
  });

  final String cameraName;
  final String fromTime;
  final String toTime;
  final List<AppChoiceData> incidents;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SecurityRecordingPeriodCardWidget(
              cameraName: cameraName, fromTime: fromTime, toTime: toTime),
          AppSectionHeader(
              title: LocaleKeys.securityRecordingLinkedIncident.tr()),
          AppChoiceList(choices: incidents),
        ],
      ),
    );
  }
}
