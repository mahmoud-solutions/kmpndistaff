import 'package:flutter/widgets.dart';

import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_detail_card.dart';
import '../../../../../core/widgets/app_info_line_data.dart';
import '../tech_shared/tech_resident_row_widget.dart';

class TechWorkingBody extends StatelessWidget {
  const TechWorkingBody({
    super.key,
    required this.workingSince,
    required this.title,
    required this.description,
    required this.facts,
    required this.residentLetter,
    required this.residentName,
    this.onCallPressed,
  });

  final String workingSince;
  final String title;
  final String description;
  final List<AppInfoLineData> facts;
  final String residentLetter;
  final String residentName;
  final VoidCallback? onCallPressed;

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
          TechResidentRowWidget(
              letter: residentLetter,
              name: residentName,
              onCallPressed: onCallPressed),
        ],
      ),
    );
  }
}
