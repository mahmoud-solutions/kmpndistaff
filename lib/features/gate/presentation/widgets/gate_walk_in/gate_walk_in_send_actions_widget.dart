import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_pinned_actions.dart';
import '../../../../../core/widgets/app_primary_button.dart';

class GateWalkInSendActionsWidget extends StatelessWidget {
  const GateWalkInSendActionsWidget(
      {super.key,
      required this.residentName,
      this.onSendPressed,
      this.explanation});

  final String residentName;

  /// Replaces «يصل الطلب إلى هاتف …» (before a resident is picked).
  final String? explanation;
  final VoidCallback? onSendPressed;

  @override
  Widget build(BuildContext context) {
    return AppPinnedActions(
      explanation: explanation ??
          LocaleKeys.gateWalkInSendHint.tr(namedArgs: {'name': residentName}),
      primary: AppPrimaryButton(
        label: LocaleKeys.gateWalkInSend.tr(),
        icon: AppIcons.send,
        onPressed: onSendPressed,
      ),
    );
  }
}
