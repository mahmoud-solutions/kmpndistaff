import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_page_header.dart';
import '../../../../../core/widgets/app_row_time_trailing.dart';
import '../../../../../core/widgets/app_selectable_filter_chip_row.dart';
import '../../../../../core/widgets/app_spaced_column.dart';
import '../../../domain/entities/facilities_booking_entity.dart';

class FacilitiesBookingsBody extends StatelessWidget {
  const FacilitiesBookingsBody(
      {super.key,
      required this.filters,
      required this.bookings,
      this.initialFilterIndex = 0,
      this.onFilterSelected,
      this.onBookingPressed,
      this.emptyState});

  final List<String> filters;
  final List<FacilitiesBookingEntity> bookings;
  final int initialFilterIndex;
  final ValueChanged<int>? onFilterSelected;
  final ValueChanged<FacilitiesBookingEntity>? onBookingPressed;

  /// Shown under the filters when there are no bookings.
  final Widget? emptyState;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(
            title: LocaleKeys.facilitiesBookingsTitle.tr(),
            subtitle: LocaleKeys.facilitiesBookingsSubtitle.tr()),
        AppSelectableFilterChipRow(
            labels: filters,
            initialIndex: initialFilterIndex,
            onSelected: onFilterSelected),
        Gap.h20,
        Padding(
          padding: AppSpace.screenHorizontal,
          child: AppSpacedColumn(
            children: [
              for (final booking in bookings)
                AppListRowCard(
                  icon: booking.icon,
                  title: booking.facility,
                  subtitle: LocaleKeys.facilitiesBookingsLine.tr(
                    namedArgs: {
                      'resident': booking.residentName,
                      'unit': booking.unit
                    },
                  ),
                  trailing: AppRowTimeTrailing(time: booking.time),
                  onTap: onBookingPressed == null
                      ? null
                      : () => onBookingPressed!(booking),
                ),
            ],
          ),
        ),
        if (bookings.isEmpty && emptyState != null) emptyState!,
      ],
    );
  }
}
