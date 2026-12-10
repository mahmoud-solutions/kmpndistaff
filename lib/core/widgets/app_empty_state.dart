import 'package:flutter/widgets.dart';

import '../extensions/context_extensions.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';
import 'app_icon_circle.dart';

class AppEmptyState extends StatelessWidget {
  const AppEmptyState(
      {super.key, required this.icon, required this.title, required this.line});

  final IconData icon;
  final String title;
  final String line;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: AppSizes.emptyStateWidth),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppIconCircle(
                icon: icon, size: AppSizes.avatarLarge, isOnCard: false),
            Gap.h16,
            Text(title,
                style: AppTextStyles.section.tint(palette.text),
                textAlign: TextAlign.center),
            Gap.h4,
            Text(line,
                style: AppTextStyles.body.tint(palette.textSecondary),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
