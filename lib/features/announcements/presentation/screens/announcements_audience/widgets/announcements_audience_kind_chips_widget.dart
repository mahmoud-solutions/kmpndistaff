import 'package:flutter/widgets.dart';

import '../../../../../../core/theme/app_dimensions.dart';
import '../../../../../../core/widgets/app_filter_chip.dart';
import '../../../../helpers/announcements_helpers.dart';

class AnnouncementsAudienceKindChipsWidget extends StatelessWidget {
  const AnnouncementsAudienceKindChipsWidget({
    super.key,
    required this.selectedKind,
    required this.onKindSelected,
  });

  final String selectedKind;
  final ValueChanged<String> onKindSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpace.s8,
      runSpacing: AppSpace.s8,
      children: [
        for (final kind in announcementAudienceKinds)
          AppFilterChip(
            label: getAudienceKindTitle(kind),
            icon: getAudienceKindIcon(kind),
            isSelected: kind == selectedKind,
            onTap: () => onKindSelected(kind),
          ),
      ],
    );
  }
}
