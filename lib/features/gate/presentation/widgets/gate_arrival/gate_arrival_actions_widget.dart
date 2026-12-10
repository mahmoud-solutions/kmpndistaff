import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_pinned_actions.dart';
import '../../../../../core/widgets/app_primary_button.dart';
import '../../../../../core/widgets/app_secondary_button.dart';
import '../../../domain/entities/gate_arrival_kind.dart';

class GateArrivalActionsWidget extends StatelessWidget {
  const GateArrivalActionsWidget({
    super.key,
    required this.kind,
    required this.explanation,
    required this.residentName,
    this.onAllowPressed,
    this.onRefusePressed,
    this.onCallPressed,
  });

  final GateArrivalKind kind;
  final String explanation;
  final String residentName;
  final VoidCallback? onAllowPressed;
  final VoidCallback? onRefusePressed;
  final VoidCallback? onCallPressed;

  @override
  Widget build(BuildContext context) {
    final refuseButton = AppSecondaryButton(
      label: LocaleKeys.gateResultRefuseEntry.tr(),
      icon: AppIcons.x,
      onPressed: onRefusePressed,
    );
    final isOutsideWindow = kind == GateArrivalKind.rideOutsideWindow;
    return AppPinnedActions(
      explanation: explanation,
      secondary: isOutsideWindow
          ? AppSecondaryButton(
              label: LocaleKeys.gateResultCallName
                  .tr(namedArgs: {'name': residentName}),
              icon: AppIcons.phone,
              onPressed: onCallPressed,
            )
          : refuseButton,
      secondaryEnd: isOutsideWindow ? refuseButton : null,
      primary: AppPrimaryButton(
        label: switch (kind) {
          GateArrivalKind.rideOnTime => LocaleKeys.gateArrivalAllowCar.tr(),
          GateArrivalKind.rideOutsideWindow =>
            LocaleKeys.gateResultAllowEntry.tr(),
          GateArrivalKind.truck => LocaleKeys.gateArrivalAllowTruck.tr(),
          GateArrivalKind.delivery => LocaleKeys.gateArrivalAllowCourier.tr(),
        },
        icon: kind == GateArrivalKind.truck ? AppIcons.truck : AppIcons.logIn,
        onPressed: onAllowPressed,
      ),
    );
  }
}
