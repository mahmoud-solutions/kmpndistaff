import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_detail_card.dart';
import '../../../../../core/widgets/app_info_line_data.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_small_pill_button.dart';

class PlannerTaskBody extends StatelessWidget {
  const PlannerTaskBody({
    super.key,
    required this.workingSince,
    required this.title,
    required this.description,
    required this.facts,
    required this.technicianLetter,
    required this.technicianName,
    required this.technicianLine,
    this.onCallPressed,
    this.photosLabel,
    this.onPhotosPressed,
  });

  final String workingSince;
  final String title;
  final String description;
  final List<AppInfoLineData> facts;
  final String technicianLetter;
  final String technicianName;
  final String technicianLine;
  final VoidCallback? onCallPressed;
  final String? photosLabel;
  final VoidCallback? onPhotosPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDetailCard(
            chipIcon: AppIcons.timer,
            chipLabel: workingSince,
            title: title,
            description: description,
            facts: facts,
          ),
          Gap.h12,
          AppListRowCard(
            letter: technicianLetter,
            title: technicianName,
            subtitle: technicianLine,
            trailing: AppSmallPillButton(
              label: LocaleKeys.commonCall.tr(),
              icon: AppIcons.phone,
              onPressed: onCallPressed ?? () {},
            ),
          ),
          if (photosLabel case final label?) ...[
            Gap.h8,
            AppListRowCard(
              icon: AppIcons.images,
              title: label,
              subtitle: LocaleKeys.techTaskTapToView.tr(),
              onTap: onPhotosPressed,
            ),
          ],
        ],
      ),
    );
  }
}
