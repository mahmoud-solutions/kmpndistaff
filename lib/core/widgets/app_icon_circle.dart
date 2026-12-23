import 'package:flutter/widgets.dart';

import '../extensions/context_extensions.dart';
import '../theme/app_dimensions.dart';

class AppIconCircle extends StatelessWidget {
  const AppIconCircle(
      {super.key, required this.icon, this.size, this.isOnCard = true});

  final IconData icon;
  final double? size;
  final bool isOnCard;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final diameter = size ?? AppSizes.avatar;
    return Container(
      width: diameter,
      height: diameter,
      alignment: Alignment.center,
      decoration: BoxDecoration(
          border: context.palette.circleBorder, //
          color: isOnCard ? palette.circle : palette.circleOnPage,
          shape: BoxShape.circle),
      child: Icon(
        icon,
        size: diameter >= AppSizes.heroCircle
            ? AppSizes.iconLarge
            : AppSizes.iconInCircle,
        color: palette.icon,
      ),
    );
  }
}
