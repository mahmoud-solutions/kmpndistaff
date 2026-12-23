import 'package:flutter/widgets.dart';

import '../../../../../../core/theme/app_dimensions.dart';
import '../../../../../../core/widgets/app_filter_chip.dart';
import '../../../../helpers/announcements_helpers.dart';

class AnnouncementsNewTypeChipsWidget extends StatelessWidget {
  const AnnouncementsNewTypeChipsWidget({
    super.key,
    required this.selectedTypeCode,
    required this.onTypeSelected,
  });

  final String selectedTypeCode;
  final ValueChanged<String> onTypeSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final typeCode in announcementTypeCodes) ...[
          if (typeCode != announcementTypeCodes.first) Gap.w8,
          Expanded(
            child: AppFilterChip(
              label: getAnnouncementTypeText(typeCode),
              icon: getAnnouncementTypeIcon(typeCode),
              isSelected: typeCode == selectedTypeCode,
              isOnCard: true,
              onTap: () => onTypeSelected(typeCode),
            ),
          ),
        ],
      ],
    );
  }
}
