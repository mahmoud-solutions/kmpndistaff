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
import '../../../../../core/widgets/app_text_field.dart';

class TechWorkingPartSheetWidget extends StatelessWidget {
  const TechWorkingPartSheetWidget({
    super.key,
    required this.initialPart,
    required this.options,
    this.onPausePressed,
    this.onCancelPressed,
    this.partController,
    this.onBringerChanged,
  });

  final String initialPart;
  final List<AppChoiceData> options;
  final VoidCallback? onPausePressed;
  final VoidCallback? onCancelPressed;
  final TextEditingController? partController;
  final ValueChanged<int>? onBringerChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(LocaleKeys.techTaskWaitingPart.tr(),
            style: AppTextStyles.section.tint(palette.text)),
        Gap.h4,
        Text(LocaleKeys.techTaskWaitingLine.tr(),
            style: AppTextStyles.secondary.tint(palette.textSecondary)),
        Gap.h16,
        AppTextField(
            label: LocaleKeys.techTaskPartLabel.tr(),
            icon: AppIcons.wrench,
            controller: partController,
            initialValue: initialPart),
        Gap.h16,
        Text(LocaleKeys.techTaskWhoBrings.tr(),
            style: AppTextStyles.label.tint(palette.textSecondary)),
        Gap.h8,
        AppChoiceList(
            choices: options, isOnCard: true, onChanged: onBringerChanged),
        Gap.h20,
        AppPrimaryButton(
            label: LocaleKeys.techTaskPause.tr(),
            icon: AppIcons.circlePause,
            onPressed: onPausePressed),
        Gap.h8,
        AppSecondaryButton(
            label: LocaleKeys.commonCancel.tr(),
            isOnCard: true,
            onPressed: onCancelPressed),
      ],
    );
  }
}
