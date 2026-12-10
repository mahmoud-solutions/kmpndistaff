import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_selectable_chip_wrap.dart';
import '../../../../../core/widgets/app_text_field.dart';

class FacilitiesCloseDetailsCardWidget extends StatelessWidget {
  const FacilitiesCloseDetailsCardWidget({
    super.key,
    required this.facilityName,
    required this.reasons,
    required this.fromTime,
    required this.toTime,
    this.onReasonChanged,
  });

  final String facilityName;
  final List<String> reasons;
  final ValueChanged<int>? onReasonChanged;
  final String fromTime;
  final String toTime;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppTextField(
            label: LocaleKeys.facilitiesCloseFacility.tr(),
            icon: AppIcons.building2,
            initialValue: facilityName,
          ),
          Gap.h16,
          Text(LocaleKeys.facilitiesCloseReason.tr(),
              style: AppTextStyles.label.tint(context.palette.textSecondary)),
          Gap.h8,
          AppSelectableChipWrap(
              labels: reasons, isOnCard: true, onSelected: onReasonChanged),
          Gap.h16,
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  label: LocaleKeys.facilitiesCloseFrom.tr(),
                  icon: AppIcons.clock,
                  initialValue: fromTime,
                ),
              ),
              Gap.w8,
              Expanded(
                child: AppTextField(
                  label: LocaleKeys.facilitiesCloseTo.tr(),
                  icon: AppIcons.clock,
                  initialValue: toTime,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
