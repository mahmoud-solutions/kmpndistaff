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

class AnnouncementsAudienceZonesWidget extends StatelessWidget {
  const AnnouncementsAudienceZonesWidget({
    super.key,
    required this.zones,
    required this.selectedZoneId,
    required this.onZoneSelected,
  });

  final List<AnnouncementZoneTargetEntity> zones;
  final int? selectedZoneId;
  final ValueChanged<int> onZoneSelected;

  @override
  Widget build(BuildContext context) {
    if (zones.isEmpty) {
      return AppListRowCard(
        icon: AppIcons.map,
        title: LocaleKeys.announcementsPickNoZones.tr(),
        showsChevron: false,
      );
    }
    final languageCode = context.locale.languageCode;
    final selectedZone = zones.where((zone) => zone.id == selectedZoneId);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppChipScrollRow( //
          children: [
            for (final zone in zones)
              AppFilterChip(
                label: getZoneName(zone, languageCode),
                isSelected: zone.id == selectedZoneId,
                onTap: () => onZoneSelected(zone.id),
              ),
          ],
        ),
        if (selectedZone.isNotEmpty) ...[
          Gap.h12,
          AppListRowCard(
            icon: AppIcons.map,
            title: getZoneName(selectedZone.first, languageCode),
            subtitle: getZoneLine(selectedZone.first),
            showsChevron: false,
          ),
        ],
      ],
    );
  }
}
