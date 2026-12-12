import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_note_field.dart';
import '../../../../../core/widgets/app_primary_button.dart';
import '../../../../../core/widgets/app_secondary_button.dart';
import '../../../../../core/widgets/app_selectable_chip_wrap.dart';

class SecurityIncidentCloseSheetWidget extends StatelessWidget {
  const SecurityIncidentCloseSheetWidget(
      {super.key,
      this.onClosePressed,
      this.onCancelPressed,
      this.line,
      this.outcomes,
      this.onOutcomeSelected,
      this.noteController,
      this.isBusy = false});

  final VoidCallback? onClosePressed;
  final VoidCallback? onCancelPressed;
  final String? line;
  final List<String>? outcomes;
  final ValueChanged<int>? onOutcomeSelected;
  final TextEditingController? noteController;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(LocaleKeys.securityIncidentClose.tr(),
            style: AppTextStyles.section.tint(palette.text)),
        Gap.h4,
        Text(line ?? LocaleKeys.securityIncidentCloseLine.tr(),
            style: AppTextStyles.secondary.tint(palette.textSecondary)),
        Gap.h16,
        AppSelectableChipWrap(
          isOutlined: true,
          labels: outcomes ??
              [
                LocaleKeys.securityIncidentOutcomeTowed.tr(),
                LocaleKeys.securityIncidentOutcomeOwner.tr(),
                LocaleKeys.securityIncidentOutcomeFalse.tr(),
              ],
          onSelected: onOutcomeSelected,
        ),
        Gap.h16,
        AppNoteField(
          label: LocaleKeys.securityIncidentNote.tr(),
          hint: LocaleKeys.securityIncidentNoteHint.tr(),
          controller: noteController,
          isOnCard: true,
        ),
        Gap.h20,
        AppPrimaryButton(
          label: LocaleKeys.securityIncidentClose.tr(),
          icon: AppIcons.circleCheck,
          isLoading: isBusy,
          onPressed: onClosePressed,
        ),
        Gap.h8,
        AppSecondaryButton(
            label: LocaleKeys.commonCancel.tr(),
            isOnCard: true,
            onPressed: onCancelPressed),
      ],
    );
  }
}
