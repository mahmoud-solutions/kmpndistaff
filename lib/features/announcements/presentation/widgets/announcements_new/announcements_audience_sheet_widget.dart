import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_choice_data.dart';
import '../../../../../core/widgets/app_primary_button.dart';
import '../../../../../core/widgets/app_selectable_selection_card_list.dart';

class AnnouncementsAudienceSheetWidget extends StatelessWidget {
  const AnnouncementsAudienceSheetWidget(
      {super.key,
      required this.audiences,
      this.onConfirmPressed,
      this.onAudienceChanged,
      this.initialIndex = 0});

  final List<AppChoiceData> audiences;
  final VoidCallback? onConfirmPressed;
  final ValueChanged<int>? onAudienceChanged;
  final int initialIndex;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(LocaleKeys.announcementsAudienceTitle.tr(),
            style: AppTextStyles.section.tint(context.palette.text)),
        Gap.h16,
        AppSelectableSelectionCardList(
            options: audiences,
            isOnCard: true,
            initialIndex: initialIndex,
            onSelected: onAudienceChanged),
        Gap.h20,
        AppPrimaryButton(
          label: LocaleKeys.announcementsAudienceConfirm.tr(),
          icon: AppIcons.check,
          onPressed: onConfirmPressed,
        ),
      ],
    );
  }
}
