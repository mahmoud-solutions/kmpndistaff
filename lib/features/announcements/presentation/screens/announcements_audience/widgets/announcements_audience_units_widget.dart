import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../../core/localization/locale_keys.dart';
import '../../../../../../core/theme/app_dimensions.dart';
import '../../../../../../core/theme/app_icons.dart';
import '../../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../../core/widgets/app_selection_card.dart';
import '../../../../../../core/widgets/app_spaced_column.dart';
import '../../../../../../core/widgets/app_text_field.dart';
import '../../../../domain/entities/announcement_targets_entity.dart';
import '../../../../helpers/announcements_helpers.dart';

class AnnouncementsAudienceUnitsWidget extends StatelessWidget {
  const AnnouncementsAudienceUnitsWidget({
    super.key,
    required this.units,
    required this.selectedUnitIds,
    required this.searchController,
    required this.onAllUnitsPressed,
    required this.onUnitPressed,
  });

  final List<AnnouncementUnitTargetEntity> units;
  final List<int> selectedUnitIds;
  final TextEditingController searchController;
  final VoidCallback onAllUnitsPressed;
  final ValueChanged<int> onUnitPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          icon: AppIcons.search,
          hint: LocaleKeys.announcementsPickSearchUnits.tr(),
          controller: searchController,
          isOnPage: true,
        ),
        Gap.h12,
        AppSelectionCard(
          icon: AppIcons.building,
          title: LocaleKeys.announcementsPickAllUnits.tr(),
          isSelected: selectedUnitIds.isEmpty,
          onTap: onAllUnitsPressed,
        ),
        Gap.h8,
        if (units.isEmpty)
          AppListRowCard(
            icon: AppIcons.search,
            title: LocaleKeys.announcementsPickNoUnits.tr(),
            showsChevron: false,
          )
        else
          AppSpacedColumn(
            children: [
              for (final unit in units)
                AppSelectionCard(
                  icon: AppIcons.house,
                  title: unit.name,
                  subtitle: getUnitLine(unit),
                  isSelected: selectedUnitIds.contains(unit.id),
                  onTap: () => onUnitPressed(unit.id),
                ),
            ],
          ),
      ],
    );
  }
}
