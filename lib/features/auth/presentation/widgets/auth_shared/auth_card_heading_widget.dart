import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_text_styles.dart';

class AuthCardHeadingWidget extends StatelessWidget {
  const AuthCardHeadingWidget(
      {super.key, required this.chip, required this.title, required this.line});

  final Widget chip;
  final String title;
  final String line;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        chip,
        Gap.h16,
        Text(title, style: AppTextStyles.title.tint(palette.text)),
        Gap.h4,
        Text(line, style: AppTextStyles.secondary.tint(palette.textSecondary)),
      ],
    );
  }
}
