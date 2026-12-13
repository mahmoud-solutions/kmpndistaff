import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_empty_state.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_page_header.dart';
import '../../../../../core/widgets/app_row_time_trailing.dart';
import '../../../../../core/widgets/app_selectable_filter_chip_row.dart';
import '../../../../../core/widgets/app_spaced_column.dart';
import '../../../domain/entities/desk_parcel_entity.dart';

class DeskParcelsBody extends StatelessWidget {
  const DeskParcelsBody(
      {super.key,
      required this.filters,
      required this.parcels,
      this.onParcelPressed,
      this.onFilterChanged,
      this.initialFilterIndex = 0,
      this.emptyLine});

  final List<String> filters;
  final List<DeskParcelEntity> parcels;
  final ValueChanged<DeskParcelEntity>? onParcelPressed;
  final ValueChanged<int>? onFilterChanged;
  final int initialFilterIndex;

  final String? emptyLine;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(
            title: LocaleKeys.deskParcelsTitle.tr(),
            subtitle: LocaleKeys.deskParcelsSubtitle.tr()),
        AppSelectableFilterChipRow(
            labels: filters,
            initialIndex: initialFilterIndex,
            onSelected: onFilterChanged),
        Gap.h20,
        Padding(
          padding: AppSpace.screenHorizontal,
          child: AppSpacedColumn(
            children: [
              if (parcels.isEmpty && emptyLine != null)
                AppEmptyState(
                    icon: AppIcons.package,
                    title: LocaleKeys.deskParcelsTitle.tr(),
                    line: emptyLine!),
              for (final parcel in parcels)
                AppListRowCard(
                  icon: AppIcons.package,
                  title: parcel.residentName,
                  subtitle: LocaleKeys.deskParcelsLine.tr(namedArgs: {
                    'carrier': parcel.carrier,
                    'unit': parcel.unit
                  }),
                  trailing: AppRowTimeTrailing(time: parcel.receivedAgo),
                  onTap: onParcelPressed == null
                      ? null
                      : () => onParcelPressed!(parcel),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
