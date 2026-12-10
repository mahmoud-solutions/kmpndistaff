import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_info_line_data.dart';
import '../../../../../core/widgets/app_info_list.dart';
import '../../../../../core/widgets/app_status_chip.dart';

class DeskParcelCardWidget extends StatelessWidget {
  const DeskParcelCardWidget(
      {super.key,
      required this.waitingSince,
      required this.title,
      required this.facts});

  final String waitingSince;
  final String title;
  final List<AppInfoLineData> facts;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppStatusChip(icon: AppIcons.clockAlert, label: waitingSince),
          Gap.h12,
          Text(title, style: AppTextStyles.title.tint(context.palette.text)),
          Gap.h16,
          AppInfoList(lines: facts),
        ],
      ),
    );
  }
}
