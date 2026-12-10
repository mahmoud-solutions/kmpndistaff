import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_choice_data.dart';
import '../../../../../core/widgets/app_choice_list.dart';
import '../../../../../core/widgets/app_primary_button.dart';
import '../../../../../core/widgets/app_secondary_button.dart';

class TechTasksAvailabilitySheetWidget extends StatelessWidget {
  const TechTasksAvailabilitySheetWidget({
    super.key,
    required this.reasons,
    required this.line,
    this.onReasonChanged,
    this.onStopPressed,
    this.onCancelPressed,
  });

  final List<AppChoiceData> reasons;
  final String line;
  final ValueChanged<int>? onReasonChanged;
  final VoidCallback? onStopPressed;
  final VoidCallback? onCancelPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(LocaleKeys.techAvailabilityTitle.tr(),
            style: AppTextStyles.section.tint(palette.text)),
        Gap.h4,
        Text(line, style: AppTextStyles.secondary.tint(palette.textSecondary)),
        Gap.h16,
        AppChoiceList(
          choices: reasons,
          isOnCard: true,
          onChanged: onReasonChanged,
        ),
        Gap.h20,
        AppPrimaryButton(
            label: LocaleKeys.techAvailabilityStop.tr(),
            icon: AppIcons.pause,
            onPressed: onStopPressed),
        Gap.h8,
        AppSecondaryButton(
            label: LocaleKeys.commonCancel.tr(),
            isOnCard: true,
            onPressed: onCancelPressed),
      ],
    );
  }
}
