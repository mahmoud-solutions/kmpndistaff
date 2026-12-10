import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_info_line_data.dart';
import '../../../../../core/widgets/app_info_list.dart';

class DeskMatchRequestCardWidget extends StatelessWidget {
  const DeskMatchRequestCardWidget({
    super.key,
    required this.label,
    required this.description,
    required this.facts,
  });

  final String label;
  final String description;
  final List<AppInfoLineData> facts;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.label.tint(palette.textSecondary)),
          Gap.h8,
          Text(description, style: AppTextStyles.body.tint(palette.text)),
          Gap.h16,
          AppInfoList(lines: facts),
        ],
      ),
    );
  }
}
