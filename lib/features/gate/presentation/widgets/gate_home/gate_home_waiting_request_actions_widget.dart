import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_card_pill_button.dart';

class GateHomeWaitingRequestActionsWidget extends StatelessWidget {
  const GateHomeWaitingRequestActionsWidget(
      {super.key, this.onCallPressed, this.onCancelPressed});

  final VoidCallback? onCallPressed;
  final VoidCallback? onCancelPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      children: [
        Expanded(
          child: AppCardPillButton(
            label: LocaleKeys.gateHomeCallResident.tr(),
            icon: AppIcons.phone,
            backgroundColor: AppColors.lime,
            foregroundColor: AppColors.ink,
            onPressed: onCallPressed ?? () {},
          ),
        ),
        Gap.w8,
        Expanded(
          child: AppCardPillButton(
            label: LocaleKeys.gateHomeCancelRequest.tr(),
            icon: AppIcons.x,
            backgroundColor: palette.circle,
            foregroundColor: palette.text,
            onPressed: onCancelPressed ?? () {},
          ),
        ),
      ],
    );
  }
}
