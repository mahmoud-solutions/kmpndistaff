import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_pinned_actions.dart';
import '../../../../../core/widgets/app_primary_button.dart';

class ShiftEndActionsWidget extends StatelessWidget {
  const ShiftEndActionsWidget(
      {super.key,
      this.nextShiftName,
      this.onHandOverPressed,
      this.isLoading = false,
      this.explanation});

  /// Who takes over; the hint leaves the name out when it is unknown.
  final String? nextShiftName;
  final VoidCallback? onHandOverPressed;
  final bool isLoading;

  /// Replaces the hint, e.g. while the shift time is not over yet.
  final String? explanation;

  @override
  Widget build(BuildContext context) {
    return AppPinnedActions(
      explanation: explanation ??
          (nextShiftName == null
          ? LocaleKeys.shiftEndHintNoName.tr()
              : LocaleKeys.shiftEndHint
                  .tr(namedArgs: {'name': nextShiftName!})),
      primary: AppPrimaryButton(
          label: LocaleKeys.shiftHandOver.tr(),
          icon: AppIcons.send,
          onPressed: onHandOverPressed,
          isLoading: isLoading),
    );
  }
}
