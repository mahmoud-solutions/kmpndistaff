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
import '../../../../../core/widgets/app_sheet_action_row.dart';
import '../../../../../core/widgets/app_text_link.dart';

class TechTaskStartSheetWidget extends StatelessWidget {
  const TechTaskStartSheetWidget({
    super.key,
    required this.placeName,
    required this.accessOptions,
    this.onAddPhotoPressed,
    this.onStartPressed,
    this.onResidentAbsentPressed,
    this.onAccessChanged,
    this.photoAttached = false,
  });

  final String placeName;
  final List<AppChoiceData> accessOptions;
  final VoidCallback? onAddPhotoPressed;
  final VoidCallback? onStartPressed;
  final VoidCallback? onResidentAbsentPressed;
  final ValueChanged<int>? onAccessChanged;
  final bool photoAttached;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(LocaleKeys.techTaskStartTitle.tr(),
            style: AppTextStyles.section.tint(palette.text)),
        Gap.h4,
        Text(placeName,
            style: AppTextStyles.secondary.tint(palette.textSecondary)),
        Gap.h16,
        AppChoiceList(
            choices: accessOptions, isOnCard: true, onChanged: onAccessChanged),
        Gap.h12,
        AppSheetActionRow(
            icon: photoAttached ? AppIcons.circleCheck : AppIcons.camera,
            label: photoAttached
                ? LocaleKeys.techBackendPhotoAttached.tr()
                : LocaleKeys.techTaskAddPhoto.tr(),
            onTap: onAddPhotoPressed),
        Gap.h16,
        AppPrimaryButton(
            label: LocaleKeys.techTaskStartWork.tr(),
            icon: AppIcons.play,
            onPressed: onStartPressed),
        Gap.h8,
        Center(
          child: AppTextLink(
              label: LocaleKeys.techTaskResidentAbsent.tr(),
              onPressed: onResidentAbsentPressed ?? () {}),
        ),
      ],
    );
  }
}
