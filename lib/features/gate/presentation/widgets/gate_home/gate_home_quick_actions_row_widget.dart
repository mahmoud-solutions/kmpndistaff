import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import 'gate_home_quick_action_pill_widget.dart';

class GateHomeQuickActionsRowWidget extends StatelessWidget {
  const GateHomeQuickActionsRowWidget({
    super.key,
    this.areAllDisabled = false,
    this.isNewVisitorDisabled = false,
    this.onNewVisitorPressed,
    this.onDeliveryPressed,
    this.onPlatePressed,
  });

  final bool areAllDisabled;
  final bool isNewVisitorDisabled;
  final VoidCallback? onNewVisitorPressed;
  final VoidCallback? onDeliveryPressed;
  final VoidCallback? onPlatePressed;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: GateHomeQuickActionPillWidget(
            icon: AppIcons.userPlus,
            label: LocaleKeys.gateHomeNewVisitor.tr(),
            isDisabled: areAllDisabled || isNewVisitorDisabled,
            onPressed: onNewVisitorPressed,
          ),
        ),
        Gap.w8,
        Expanded(
          child: GateHomeQuickActionPillWidget(
            icon: AppIcons.package,
            label: LocaleKeys.gateHomeDelivery.tr(),
            isDisabled: areAllDisabled,
            onPressed: onDeliveryPressed,
          ),
        ),
        Gap.w8,
        Expanded(
          child: GateHomeQuickActionPillWidget(
            icon: AppIcons.car,
            label: LocaleKeys.gateHomePlate.tr(),
            isDisabled: areAllDisabled,
            onPressed: onPlatePressed,
          ),
        ),
      ],
    );
  }
}
