import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_dark_info_card.dart';
import '../../../../../core/widgets/app_selectable_chip_wrap.dart';
import '../../../../../core/widgets/app_text_field.dart';

class ResidentsEditRuleBody extends StatelessWidget {
  const ResidentsEditRuleBody({
    super.key,
    required this.fromTime,
    required this.toTime,
    required this.durations,
    required this.initialDurationIndex,
    required this.impactLine,
    this.fromController,
    this.toController,
    this.onDurationSelected,
  });

  final String fromTime;
  final String toTime;
  final List<String> durations;
  final int initialDurationIndex;
  final String impactLine;
  final TextEditingController? fromController;
  final TextEditingController? toController;
  final ValueChanged<int>? onDurationSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: AppTextField(
                        label: LocaleKeys.residentsRulesFromHour.tr(),
                        icon: AppIcons.clock,
                        controller: fromController,
                        initialValue: fromController == null ? fromTime : null,
                        keyboardType: TextInputType.datetime,
                        isLeftToRight: true,
                      ),
                    ),
                    Gap.w8,
                    Expanded(
                      child: AppTextField(
                        label: LocaleKeys.residentsRulesToHour.tr(),
                        icon: AppIcons.clock,
                        controller: toController,
                        initialValue: toController == null ? toTime : null,
                        keyboardType: TextInputType.datetime,
                        isLeftToRight: true,
                      ),
                    ),
                  ],
                ),
                Gap.h16,
                Text(LocaleKeys.residentsRulesMaxVisit.tr(),
                    style: AppTextStyles.label
                        .tint(context.palette.textSecondary)),
                Gap.h8,
                AppSelectableChipWrap(
                    labels: durations,
                    initialIndex: initialDurationIndex,
                    onSelected: onDurationSelected,
                    isOnCard: true),
              ],
            ),
          ),
          Gap.h12,
          AppDarkInfoCard(
              icon: AppIcons.info,
              title: LocaleKeys.residentsRulesImpact.tr(),
              line: impactLine),
        ],
      ),
    );
  }
}
