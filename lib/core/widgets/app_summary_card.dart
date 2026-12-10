import 'package:flutter/widgets.dart';

import '../extensions/context_extensions.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';
import 'app_card.dart';

class AppSummaryCard extends StatelessWidget {
  const AppSummaryCard({super.key, required this.title, this.line, this.chip});

  final String title;
  final String? line;
  final Widget? chip;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (chip != null) ...[chip!, Gap.h12],
          Text(title, style: AppTextStyles.bigNumber.tint(palette.text)),
          if (line != null) ...[
            Gap.h4,
            Text(line!, style: AppTextStyles.body.tint(palette.textSecondary))
          ],
        ],
      ),
    );
  }
}
