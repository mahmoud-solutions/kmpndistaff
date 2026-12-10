import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_row_time_trailing.dart';
import '../../../../../core/widgets/app_spaced_column.dart';
import '../../../domain/entities/facilities_affected_booking_entity.dart';
import 'facilities_close_details_card_widget.dart';

class FacilitiesCloseBody extends StatelessWidget {
  const FacilitiesCloseBody({
    super.key,
    required this.facilityName,
    required this.reasons,
    required this.fromTime,
    required this.toTime,
    required this.affected,
    this.onReasonChanged,
  });

  final String facilityName;
  final List<String> reasons;
  final ValueChanged<int>? onReasonChanged;
  final String fromTime;
  final String toTime;
  final List<FacilitiesAffectedBookingEntity> affected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FacilitiesCloseDetailsCardWidget(
            facilityName: facilityName,
            reasons: reasons,
            onReasonChanged: onReasonChanged,
            fromTime: fromTime,
            toTime: toTime,
          ),
          Gap.h24,
          Text(LocaleKeys.facilitiesCloseAffected.tr(),
              style: AppTextStyles.label.tint(context.palette.textSecondary)),
          Gap.h8,
          AppSpacedColumn(
            children: [
              for (final booking in affected)
                AppListRowCard(
                  letter: booking.letter,
                  title: booking.name,
                  subtitle: booking.unit,
                  trailing: AppRowTimeTrailing(time: booking.time),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
