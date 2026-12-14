import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_primary_button.dart';
import '../../../../../core/widgets/app_selectable_chip_wrap.dart';

class PlannerScheduleSheetWidget extends StatelessWidget {
  const PlannerScheduleSheetWidget({
    super.key,
    required this.dayLabels,
    required this.windowLabels,
    required this.dayIndex,
    required this.windowIndex,
    this.onDayChanged,
    this.onWindowChanged,
    this.onSavePressed,
  });

  final List<String> dayLabels;
  final List<String> windowLabels;
  final int dayIndex;
  final int windowIndex;
  final ValueChanged<int>? onDayChanged;
  final ValueChanged<int>? onWindowChanged;
  final VoidCallback? onSavePressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(LocaleKeys.plannerBackendAppointmentTitle.tr(),
            style: AppTextStyles.section.tint(palette.text)),
        Gap.h16,
        Text(LocaleKeys.plannerBackendChooseDay.tr(),
            style: AppTextStyles.label.tint(palette.textSecondary)),
        Gap.h8,
        AppSelectableChipWrap(
          labels: dayLabels,
          initialIndex: dayIndex,
          onSelected: onDayChanged,
          isOnCard: true,
        ),
        Gap.h16,
        Text(LocaleKeys.plannerBackendChooseWindow.tr(),
            style: AppTextStyles.label.tint(palette.textSecondary)),
        Gap.h8,
        AppSelectableChipWrap(
          labels: windowLabels,
          initialIndex: windowIndex,
          onSelected: onWindowChanged,
          isOnCard: true,
        ),
        Gap.h24,
        AppPrimaryButton(
          label: LocaleKeys.plannerBackendSaveAppointment.tr(),
          icon: AppIcons.calendar,
          onPressed: onSavePressed,
        ),
      ],
    );
  }
}
