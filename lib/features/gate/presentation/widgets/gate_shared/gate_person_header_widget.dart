import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_letter_avatar.dart';

class GatePersonHeaderWidget extends StatelessWidget {
  const GatePersonHeaderWidget(
      {super.key,
      required this.letter,
      required this.name,
      required this.line});

  final String letter;
  final String name;
  final String line;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      children: [
        AppLetterAvatar(letter: letter),
        Gap.w12,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: AppTextStyles.section.tint(palette.text)),
              Text(line,
                  style: AppTextStyles.secondary.tint(palette.textSecondary)),
            ],
          ),
        ),
      ],
    );
  }
}
