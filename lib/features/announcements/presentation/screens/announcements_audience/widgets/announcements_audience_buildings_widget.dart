import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../../core/localization/locale_keys.dart';
import '../../../../../../core/theme/app_dimensions.dart';
import '../../../../../../core/theme/app_icons.dart';
import '../../../../../../core/widgets/app_chip_scroll_row.dart'; //
import '../../../../../../core/widgets/app_filter_chip.dart';
import '../../../../../../core/widgets/app_list_row_card.dart';
import '../../../../domain/entities/announcement_targets_entity.dart';
import '../../../../helpers/announcements_helpers.dart';

class AnnouncementsAudienceBuildingsWidget extends StatelessWidget {
  const AnnouncementsAudienceBuildingsWidget({
    super.key,
    required this.buildings,
    required this.selectedBuildingId,
    required this.onBuildingSelected,
  });

  final List<AnnouncementBuildingTargetEntity> buildings;
  final int? selectedBuildingId;
  final ValueChanged<int> onBuildingSelected;

  @override
  Widget build(BuildContext context) {
    if (buildings.isEmpty) {
      return AppListRowCard(
        icon: AppIcons.building,
        title: LocaleKeys.announcementsPickNoBuildings.tr(),
        showsChevron: false,
      );
    }
    final languageCode = context.locale.languageCode;
    final selectedBuilding =
        buildings.where((building) => building.id == selectedBuildingId);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppChipScrollRow( //
          children: [
            for (final building in buildings)
              AppFilterChip(
                label: getBuildingName(building.number),
                isSelected: building.id == selectedBuildingId,
                onTap: () => onBuildingSelected(building.id),
              ),
          ],
        ),
        if (selectedBuilding.isNotEmpty) ...[
          Gap.h12,
          AppListRowCard(
            icon: AppIcons.building,
            title: getBuildingName(selectedBuilding.first.number),
            subtitle: getBuildingLine(selectedBuilding.first, languageCode),
            showsChevron: false,
          ),
        ],
      ],
    );
  }
}
