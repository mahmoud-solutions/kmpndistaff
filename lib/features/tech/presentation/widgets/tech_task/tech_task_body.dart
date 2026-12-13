import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/helpers/helper_functions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_detail_card.dart';
import '../../../../../core/widgets/app_info_line_data.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../tech_shared/tech_resident_row_widget.dart';

class TechTaskBody extends StatelessWidget {
  const TechTaskBody({
    super.key,
    required this.reference,
    required this.title,
    required this.description,
    required this.facts,
    required this.residentLetter,
    required this.residentName,
    this.onCallPressed,
    this.onPhotosPressed,
    this.photosLabel,
  });

  final String reference;
  final String title;
  final String description;
  final List<AppInfoLineData> facts;
  final String residentLetter;
  final String residentName;
  final VoidCallback? onCallPressed;
  final VoidCallback? onPhotosPressed;
  final String? photosLabel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDetailCard(
            chipIcon: AppIcons.wrench,
            chipLabel: ltrIsolate(reference),
            title: title,
            description: description,
            facts: facts,
          ),
          Gap.h12,
          TechResidentRowWidget(
              letter: residentLetter,
              name: residentName,
              onCallPressed: onCallPressed),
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
