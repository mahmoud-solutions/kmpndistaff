import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../../core/extensions/context_extensions.dart';
import '../../../../../../core/localization/locale_keys.dart';
import '../../../../../../core/theme/app_dimensions.dart';
import '../../../../../../core/theme/app_text_styles.dart';
import '../../../../../../core/widgets/app_selection_card.dart';
import '../../../../../../core/widgets/app_spaced_column.dart';
import '../../../../helpers/announcements_helpers.dart';

class AnnouncementsNewWhenSheetWidget extends StatelessWidget {
  const AnnouncementsNewWhenSheetWidget({
    super.key,
    required this.selectedWhenKind,
    required this.onWhenSelected,
  });

  final String selectedWhenKind;
  final ValueChanged<String> onWhenSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(LocaleKeys.announcementsWhenTitle.tr(),
            style: AppTextStyles.section.tint(context.palette.text)),
        Gap.h16,
        AppSpacedColumn(
          children: [
            for (final whenKind in announcementWhenKinds)
              AppSelectionCard(
                icon: getAnnouncementWhenIcon(whenKind),
                title: getAnnouncementWhenTitle(whenKind),
                subtitle: getAnnouncementWhenLine(whenKind),
                isSelected: whenKind == selectedWhenKind,
                isOnCard: true,
                onTap: () => onWhenSelected(whenKind),
              ),
          ],
        ),
      ],
    );
  }
}
