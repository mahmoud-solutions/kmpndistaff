import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_pinned_actions.dart';
import '../../../../../core/widgets/app_primary_button.dart';
import '../../../../../core/widgets/app_secondary_button.dart';

class SecurityIncidentActionsWidget extends StatelessWidget {
  const SecurityIncidentActionsWidget({
    super.key,
    required this.reporterName,
    required this.reporterFirstName,
    this.onCallPressed,
    this.onCameraPressed,
    this.onClosePressed,
  });

  final String reporterName;
  final String reporterFirstName;
  final VoidCallback? onCallPressed;
  final VoidCallback? onCameraPressed;
  final VoidCallback? onClosePressed;

  @override
  Widget build(BuildContext context) {
    return AppPinnedActions(
      explanation:
          LocaleKeys.securityIncidentHint.tr(namedArgs: {'name': reporterName}),
      secondary: AppSecondaryButton(
        label: LocaleKeys.securityIncidentCallName
            .tr(namedArgs: {'name': reporterFirstName}),
        icon: AppIcons.phone,
        onPressed: onCallPressed,
      ),
      secondaryEnd: AppSecondaryButton(
        label: LocaleKeys.securityIncidentCameraRecording.tr(),
        icon: AppIcons.video,
        onPressed: onCameraPressed,
      ),
      primary: AppPrimaryButton(
        label: LocaleKeys.securityIncidentClose.tr(),
        icon: AppIcons.circleCheck,
        onPressed: onClosePressed,
      ),
    );
  }
}
