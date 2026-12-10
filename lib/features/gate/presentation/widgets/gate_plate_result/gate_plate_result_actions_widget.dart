import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_pinned_actions.dart';
import '../../../../../core/widgets/app_primary_button.dart';
import '../../../../../core/widgets/app_secondary_button.dart';
import '../../../domain/entities/gate_plate_result.dart';

class GatePlateResultActionsWidget extends StatelessWidget {
  const GatePlateResultActionsWidget({
    super.key,
    required this.result,
    required this.ownerName,
    this.onPrimaryPressed,
    this.onSecondaryPressed,
  });

  final GatePlateResult result;
  final String ownerName;
  final VoidCallback? onPrimaryPressed;
  final VoidCallback? onSecondaryPressed;

  @override
  Widget build(BuildContext context) {
    final isRegistered = result == GatePlateResult.registered;
    return AppPinnedActions(
      secondary: AppSecondaryButton(
        label: isRegistered
            ? LocaleKeys.gatePlateOpenProfile.tr(namedArgs: {'name': ownerName})
            : LocaleKeys.gatePlateReportCar.tr(),
        icon: isRegistered ? AppIcons.user : AppIcons.triangleAlert,
        onPressed: onSecondaryPressed,
      ),
      primary: AppPrimaryButton(
        label: isRegistered
            ? LocaleKeys.gatePlateLogCarEntry.tr()
            : LocaleKeys.gatePlateRegisterVisitor.tr(),
        icon: isRegistered ? AppIcons.logIn : AppIcons.userPlus,
        onPressed: onPrimaryPressed,
      ),
    );
  }
}
