import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/helpers/helper_functions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/widgets/app_pinned_actions.dart';
import '../../../../../core/widgets/app_primary_button.dart';
import '../../../domain/entities/break_type_entity.dart';

class BreakTimeActionsWidget extends StatelessWidget {
  const BreakTimeActionsWidget(
      {super.key,
      required this.type,
      this.onStartPressed,
      this.isLoading = false});

  final BreakTypeEntity type;
  final VoidCallback? onStartPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return AppPinnedActions(
      explanation: LocaleKeys.breakTimeEndsHint
          .tr(namedArgs: {'time': formatClock(type.endsAt)}),
      primary: AppPrimaryButton(
          label: type.startLabel,
          icon: type.icon,
          onPressed: onStartPressed,
          isLoading: isLoading),
    );
  }
}
