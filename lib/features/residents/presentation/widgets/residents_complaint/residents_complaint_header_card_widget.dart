import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_status_chip.dart';

class ResidentsComplaintHeaderCardWidget extends StatelessWidget {
  const ResidentsComplaintHeaderCardWidget({
    super.key,
    required this.statusIcon,
    required this.statusLabel,
    required this.title,
    required this.from,
  });

  final IconData statusIcon;
  final String statusLabel;
  final String title;
  final String from;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppStatusChip(icon: statusIcon, label: statusLabel),
          Gap.h8,
          Text(title, style: AppTextStyles.navTitle.tint(palette.text)),
          Gap.h4,
          Text(from,
              style: AppTextStyles.secondary.tint(palette.textSecondary)),
        ],
      ),
    );
  }
}
