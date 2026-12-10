import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_page_header.dart';
import '../../../../../core/widgets/app_selectable_filter_chip_row.dart';
import '../../../../../core/widgets/app_spaced_column.dart';
import '../../../../../core/widgets/app_text_field.dart';
import '../../../domain/entities/residents_unit_entity.dart';

class ResidentsUnitsBody extends StatelessWidget {
  const ResidentsUnitsBody(
      {super.key,
      required this.filters,
      required this.units,
      this.onUnitPressed,
      this.initialFilterIndex = 0,
      this.onFilterSelected});

  final List<String> filters;
  final List<ResidentsUnitEntity> units;
  final ValueChanged<ResidentsUnitEntity>? onUnitPressed;
  final int initialFilterIndex;
  final ValueChanged<int>? onFilterSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(
            title: LocaleKeys.residentsUnitsTitle.tr(),
            subtitle: LocaleKeys.residentsUnitsSubtitle.tr()),
        Padding(
          padding: AppSpace.screenHorizontal,
          child: AppTextField(
              icon: AppIcons.search,
              hint: LocaleKeys.residentsUnitsSearch.tr(),
              isOnPage: true),
        ),
        Gap.h20,
        AppSelectableFilterChipRow(
            labels: filters,
            initialIndex: initialFilterIndex,
            onSelected: onFilterSelected),
        Gap.h20,
        Padding(
          padding: AppSpace.screenHorizontal,
          child: AppSpacedColumn(
            children: [
              for (final unit in units)
                AppListRowCard(
                  icon: unit.icon,
                  title: unit.name,
                  subtitle: unit.line,
                  onTap:
                      onUnitPressed == null ? null : () => onUnitPressed!(unit),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
