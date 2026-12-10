import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_secondary_button.dart';

class DeskHomeActionsWidget extends StatelessWidget {
  const DeskHomeActionsWidget(
      {super.key, this.onReceiveParcelPressed, this.onFoundSomethingPressed});

  final VoidCallback? onReceiveParcelPressed;
  final VoidCallback? onFoundSomethingPressed;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: AppSecondaryButton(
            label: LocaleKeys.deskHomeReceiveParcel.tr(),
            icon: AppIcons.packagePlus,
            onPressed: onReceiveParcelPressed,
          ),
        ),
        Gap.w8,
        Expanded(
          child: AppSecondaryButton(
            label: LocaleKeys.deskHomeFoundSomething.tr(),
            icon: AppIcons.hand,
            onPressed: onFoundSomethingPressed,
          ),
        ),
      ],
    );
  }
}
