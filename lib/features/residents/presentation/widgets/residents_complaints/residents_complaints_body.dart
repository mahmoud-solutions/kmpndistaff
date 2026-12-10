import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_page_header.dart';
import '../../../../../core/widgets/app_row_time_trailing.dart';
import '../../../../../core/widgets/app_selectable_filter_chip_row.dart';
import '../../../../../core/widgets/app_spaced_column.dart';
import '../../../domain/entities/residents_complaint_entity.dart';

class ResidentsComplaintsBody extends StatelessWidget {
  const ResidentsComplaintsBody(
      {super.key,
      required this.filters,
      required this.complaints,
      this.onComplaintPressed,
      this.initialFilterIndex = 0,
      this.onFilterSelected});

  final List<String> filters;
  final List<ResidentsComplaintEntity> complaints;
  final ValueChanged<ResidentsComplaintEntity>? onComplaintPressed;
  final int initialFilterIndex;
  final ValueChanged<int>? onFilterSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(
          title: LocaleKeys.residentsComplaintsTitle.tr(),
          subtitle: LocaleKeys.residentsComplaintsSubtitle.tr(),
        ),
        AppSelectableFilterChipRow(
            labels: filters,
            initialIndex: initialFilterIndex,
            onSelected: onFilterSelected),
        Gap.h20,
        Padding(
          padding: AppSpace.screenHorizontal,
          child: AppSpacedColumn(
            children: [
              for (final complaint in complaints)
                AppListRowCard(
                  icon: complaint.icon,
                  title: complaint.title,
                  subtitle: complaint.from,
                  trailing: AppRowTimeTrailing(time: complaint.time),
                  onTap: onComplaintPressed == null
                      ? null
                      : () => onComplaintPressed!(complaint),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
