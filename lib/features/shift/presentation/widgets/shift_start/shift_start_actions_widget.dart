import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_pinned_actions.dart';
import '../../../../../core/widgets/app_primary_button.dart';

class ShiftStartActionsWidget extends StatelessWidget {
  const ShiftStartActionsWidget(
      {super.key, this.fromName, this.onStartPressed, this.isLoading = false});

  /// Who hands over; the hint leaves the name out when it is unknown.
  final String? fromName;
  final VoidCallback? onStartPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return AppPinnedActions(
      explanation: fromName == null
          ? LocaleKeys.shiftStartHintNoName.tr()
          : LocaleKeys.shiftStartHint.tr(namedArgs: {'name': fromName!}),
      primary: AppPrimaryButton(
          label: LocaleKeys.shiftStart.tr(),
          icon: AppIcons.play,
          onPressed: onStartPressed,
          isLoading: isLoading),
    );
  }
}
