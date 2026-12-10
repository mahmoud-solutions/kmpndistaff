import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_pinned_actions.dart';
import '../../../../../core/widgets/app_primary_button.dart';
import '../../../../../core/widgets/app_secondary_button.dart';

class SecurityGuardActionsWidget extends StatelessWidget {
  const SecurityGuardActionsWidget(
      {super.key,
      required this.firstName,
      this.onShowOnMapPressed,
      this.onCallPressed});

  final String firstName;
  final VoidCallback? onShowOnMapPressed;
  final VoidCallback? onCallPressed;

  @override
  Widget build(BuildContext context) {
    return AppPinnedActions(
      secondary: AppSecondaryButton(
        label: LocaleKeys.securityGuardShowOnMap.tr(),
        icon: AppIcons.map,
        onPressed: onShowOnMapPressed,
      ),
      primary: AppPrimaryButton(
        label: LocaleKeys.securityIncidentCallName
            .tr(namedArgs: {'name': firstName}),
        icon: AppIcons.phone,
        onPressed: onCallPressed,
      ),
    );
  }
}
