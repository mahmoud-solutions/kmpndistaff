import 'package:flutter/widgets.dart';

import '../extensions/context_extensions.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';
import 'app_card.dart';
import 'app_info_line_data.dart';
import 'app_info_list.dart';
import 'app_status_chip.dart';

class AppDetailCard extends StatelessWidget {
  const AppDetailCard({
    super.key,
    required this.chipIcon,
    required this.chipLabel,
    required this.title,
    required this.description,
    required this.facts,
  });

  final IconData chipIcon;
  final String chipLabel;
  final String title;
  final String description;
  final List<AppInfoLineData> facts;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppStatusChip(icon: chipIcon, label: chipLabel),
          Gap.h12,
          Text(title, style: AppTextStyles.title.tint(palette.text)),
          Gap.h8,
          Text(description, style: AppTextStyles.body.tint(palette.text)),
          Gap.h16,
          AppInfoList(lines: facts),
        ],
      ),
    );
  }
}
