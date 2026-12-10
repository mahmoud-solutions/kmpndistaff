import 'package:flutter/widgets.dart';

import '../extensions/context_extensions.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';

class AppLetterAvatar extends StatelessWidget {
  const AppLetterAvatar(
      {super.key, required this.letter, this.size, this.isOnCard = true});

  final String letter;
  final double? size;
  final bool isOnCard;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final diameter = size ?? AppSizes.avatar;
    final style = diameter >= AppSizes.avatarLarge
        ? AppTextStyles.bigNumber
        : AppTextStyles.rowTitle;
    return Container(
      width: diameter,
      height: diameter,
      alignment: Alignment.center,
      decoration: BoxDecoration(
          color: isOnCard ? palette.circle : palette.circleOnPage,
          shape: BoxShape.circle),
      child: Text(letter,
          style: style.tint(palette.isDark ? AppColors.lime : AppColors.ink)),
    );
  }
}
