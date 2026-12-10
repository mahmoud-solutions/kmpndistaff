import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_info_line_data.dart';
import '../../../../../core/widgets/app_info_list.dart';
import '../../../../../core/widgets/app_photo_placeholder.dart';
import '../../../../../core/widgets/app_selectable_segmented_control.dart';

class ResidentsIdReviewBody extends StatelessWidget {
  const ResidentsIdReviewBody(
      {super.key, required this.sides, required this.facts});

  final List<String> sides;
  final List<AppInfoLineData> facts;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSelectableSegmentedControl(labels: sides),
          Gap.h12,
          AppPhotoPlaceholder(
              icon: AppIcons.idCard,
              semanticLabel: LocaleKeys.residentsRegistrationReviewCard.tr()),
          Gap.h12,
          AppCard(child: AppInfoList(lines: facts)),
        ],
      ),
    );
  }
}
