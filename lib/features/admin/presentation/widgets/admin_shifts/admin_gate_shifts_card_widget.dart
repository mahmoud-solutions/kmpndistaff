import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_info_line_data.dart';
import '../../../../../core/widgets/app_info_list.dart';
import '../../../domain/entities/admin_gate_shifts_entity.dart';
import 'admin_uncovered_shift_widget.dart';

class AdminGateShiftsCardWidget extends StatelessWidget {
  const AdminGateShiftsCardWidget(
      {super.key, required this.gate, this.onCoverPressed});

  final AdminGateShiftsEntity gate;
  final VoidCallback? onCoverPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final unguarded = LocaleKeys.adminShiftsUnguarded.tr();
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(AppIcons.doorOpen,
                  size: AppSizes.iconInCircle, color: palette.iconPlain),
              Gap.w8,
              Expanded(
                  child: Text(gate.gateName,
                      style: AppTextStyles.rowTitle.tint(palette.text))),
            ],
          ),
          Gap.h8,
          AppInfoList(
            lines: [
              AppInfoLineData(
                  icon: AppIcons.sun,
                  label: LocaleKeys.adminShiftsMorning.tr(),
                  value: gate.morning),
              AppInfoLineData(
                  icon: AppIcons.sunset,
                  label: LocaleKeys.adminShiftsEvening.tr(),
                  value: gate.evening),
              AppInfoLineData(
                icon: AppIcons.moon,
                label: LocaleKeys.adminShiftsNight.tr(),
                value: gate.night ?? unguarded,
                trailing: gate.night == null
                    ? AdminUncoveredShiftWidget(onCoverPressed: onCoverPressed)
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
