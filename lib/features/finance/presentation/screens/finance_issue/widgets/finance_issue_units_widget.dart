import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../../core/localization/locale_keys.dart';
import '../../../../../../core/theme/app_dimensions.dart';
import '../../../../../../core/theme/app_icons.dart';
import '../../../../../../core/widgets/app_chip_scroll_row.dart';
import '../../../../../../core/widgets/app_filter_chip.dart';
import '../../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../../core/widgets/app_selection_card.dart';
import '../../../../../../core/widgets/app_spaced_column.dart';
import '../../../../../../core/widgets/app_text_field.dart';
import '../../../../domain/entities/finance_issue_form_entity.dart';
import '../../../../helpers/finance_helpers.dart';

class FinanceIssueUnitsWidget extends StatelessWidget {
  const FinanceIssueUnitsWidget({
    super.key,
    required this.form,
    required this.searchController,
    required this.onBuildingSelected,
    required this.onUnitPressed,
  });

  final FinanceIssueFormEntity form;
  final TextEditingController searchController;
  final ValueChanged<int> onBuildingSelected;
  final ValueChanged<int> onUnitPressed;

  @override
  Widget build(BuildContext context) {
    final building = getBuildingOf(form.buildings, form.buildingId);
    final isSearching = form.query.trim().isNotEmpty;
    final matches = getMatchingUnits(form.buildings, form.query);
    final languageCode = context.locale.languageCode;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          icon: AppIcons.search,
          hint: LocaleKeys.financeIssueV2SearchUnits.tr(),
          controller: searchController,
          isOnPage: true,
        ),
        Gap.h12,
        AppChipScrollRow(
          children: [
            for (final item in form.buildings)
              AppFilterChip(
                label: getBuildingName(item.number),
                isSelected: !isSearching && item.id == form.buildingId,
                onTap: () => onBuildingSelected(item.id),
              ),
          ],
        ),
        Gap.h12,
        AppListRowCard(
          icon: AppIcons.building,
          title: isSearching || building == null
              ? LocaleKeys.financeIssueV2PickBuilding.tr()
              : '${getBuildingName(building.number)} · '
                  '${getBuildingZoneText(building, languageCode)}',
          subtitle: getChosenUnitsText(form.unitIds.length),
          showsChevron: false,
        ),
        Gap.h12,
        if (isSearching && matches.isEmpty)
          AppListRowCard(
            icon: AppIcons.search,
            title: LocaleKeys.financeIssueV2NoUnits.tr(),
            showsChevron: false,
          )
        else if (isSearching)
          AppSpacedColumn(
            children: [
              for (final (unit, unitBuilding) in matches)
                AppSelectionCard(
                  icon: AppIcons.house,
                  title: unit.name,
                  subtitle: [unit.ownerName, getBuildingName(unitBuilding.number)]
                      .whereType<String>()
                      .join(' · '),
                  isSelected: form.unitIds.contains(unit.id),
                  onTap: () => onUnitPressed(unit.id),
                ),
            ],
          )
        else if (building != null)
          AppSpacedColumn(
            children: [
              for (final unit in building.units)
                AppSelectionCard(
                  icon: AppIcons.house,
                  title: unit.name,
                  subtitle: unit.ownerName,
                  isSelected: form.unitIds.contains(unit.id),
                  onTap: () => onUnitPressed(unit.id),
                ),
            ],
          ),
      ],
    );
  }
}
