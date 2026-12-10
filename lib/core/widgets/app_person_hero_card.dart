import 'package:flutter/widgets.dart';

import '../extensions/context_extensions.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';
import 'app_card.dart';
import 'app_letter_avatar.dart';

class AppPersonHeroCard extends StatelessWidget {
  const AppPersonHeroCard(
      {super.key,
      required this.letter,
      required this.name,
      required this.line,
      this.chip});

  final String letter;
  final String name;
  final String line;
  final Widget? chip;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppCard(
      child: Column(
        children: [
          AppLetterAvatar(letter: letter, size: AppSizes.avatarLarge),
          Gap.h12,
          Text(name,
              textAlign: TextAlign.center,
              style: AppTextStyles.section.tint(palette.text)),
          Text(line,
              textAlign: TextAlign.center,
              style: AppTextStyles.secondary.tint(palette.textSecondary)),
          if (chip != null) ...[Gap.h12, chip!],
        ],
      ),
    );
  }
}
