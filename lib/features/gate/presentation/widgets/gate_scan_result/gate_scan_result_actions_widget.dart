import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_pinned_actions.dart';
import '../../../../../core/widgets/app_primary_button.dart';
import '../../../../../core/widgets/app_secondary_button.dart';
import '../../../domain/entities/gate_scan_status.dart';

class GateScanResultActionsWidget extends StatelessWidget {
  const GateScanResultActionsWidget({
    super.key,
    required this.status,
    required this.explanation,
    this.residentName,
    this.onPrimaryPressed,
    this.onSecondaryPressed,
  });

  final GateScanStatus status;
  final String explanation;
  final String? residentName;
  final VoidCallback? onPrimaryPressed;
  final VoidCallback? onSecondaryPressed;

  @override
  Widget build(BuildContext context) {
    return AppPinnedActions(
      explanation: explanation,
      secondary: switch (status) {
        GateScanStatus.allowed || GateScanStatus.worker => AppSecondaryButton(
            label: LocaleKeys.gateResultRefuseEntry.tr(),
            icon: AppIcons.x,
            onPressed: onSecondaryPressed,
          ),
        GateScanStatus.refused => AppSecondaryButton(
            label: LocaleKeys.gateResultCallName
                .tr(namedArgs: {'name': residentName ?? ''}),
            icon: AppIcons.phone,
            onPressed: onSecondaryPressed,
          ),
        GateScanStatus.lockdown => AppSecondaryButton(
            label: LocaleKeys.gateResultCallControlRoom.tr(),
            icon: AppIcons.phone,
            onPressed: onSecondaryPressed,
          ),
        GateScanStatus.resident => null,
      },
      primary: switch (status) {
        GateScanStatus.allowed => AppPrimaryButton(
            label: LocaleKeys.gateResultAllowEntry.tr(),
            icon: AppIcons.logIn,
            onPressed: onPrimaryPressed,
          ),
        GateScanStatus.worker => AppPrimaryButton(
            label: LocaleKeys.gateResultKeepIdAndAllow.tr(),
            icon: AppIcons.idCard,
            onPressed: onPrimaryPressed,
          ),
        GateScanStatus.refused => AppPrimaryButton(
            label: LocaleKeys.gateResultLogRefusal.tr(),
            icon: AppIcons.check,
            onPressed: onPrimaryPressed,
          ),
        GateScanStatus.resident => AppPrimaryButton(
            label: LocaleKeys.gateResultScanNext.tr(),
            icon: AppIcons.scanLine,
            onPressed: onPrimaryPressed,
          ),
        GateScanStatus.lockdown => AppPrimaryButton(
            label: LocaleKeys.gateResultBackToScan.tr(),
            icon: AppIcons.scanLine,
            onPressed: onPrimaryPressed,
          ),
      },
    );
  }
}
