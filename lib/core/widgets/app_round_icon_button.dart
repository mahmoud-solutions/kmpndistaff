import 'package:flutter/widgets.dart';

import '../extensions/context_extensions.dart';
import '../theme/app_dimensions.dart';
import 'app_pressable.dart';

class AppRoundIconButton extends StatelessWidget {
  const AppRoundIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    this.onPressed,
    this.isOnCard = false,
    this.isFilled = false,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback? onPressed;
  final bool isOnCard;
  final bool isFilled;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppPressable(
      onTap: onPressed,
      semanticLabel: semanticLabel,
      builder: (context, pressed) => Container(
        width: AppSizes.roundButton,
        height: AppSizes.roundButton,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: context.palette.circleBorder, //
          color: pressed
              ? palette.pressed
              : isFilled
                  ? palette.selected
                  : (isOnCard ? palette.circle : palette.circleOnPage),
          shape: BoxShape.circle,
        ),
        child: Icon(icon,
            size: AppSizes.icon,
            color: isFilled ? palette.selectedText : palette.iconPlain),
      ),
    );
  }
}
