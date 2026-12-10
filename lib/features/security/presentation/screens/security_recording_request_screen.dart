import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_choice_data.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../widgets/security_recording/security_recording_body.dart';

class SecurityRecordingRequestScreen extends StatelessWidget {
  const SecurityRecordingRequestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.securityRecordingTitle.tr()),
      body: SecurityRecordingBody(
        cameraName: LocaleKeys.securitySampleGate2Parking.tr(),
        fromTime: '02:30',
        toTime: '03:00',
        incidents: [
          AppChoiceData(
            icon: AppIcons.car,
            title: LocaleKeys.securitySampleAbandonedCar.tr(),
            line: LocaleKeys.commonSince
                .tr(namedArgs: {'time': formatClock('02:40')}),
          ),
          AppChoiceData(
            icon: AppIcons.circleSlash,
            title: LocaleKeys.securityRecordingNoIncident.tr(),
            line: LocaleKeys.securityRecordingReviewOnly.tr(),
          ),
        ],
      ),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.securityRecordingHint
            .tr(namedArgs: {'minutes': ltrIsolate('15')}),
        primary: AppPrimaryButton(
          label: LocaleKeys.securityRecordingSend.tr(),
          icon: AppIcons.send,
          onPressed: () => context.pop(),
        ),
      ),
    );
  }
}
