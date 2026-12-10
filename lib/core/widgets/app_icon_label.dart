import 'package:flutter/widgets.dart';

import '../theme/app_dimensions.dart';

class AppIconLabel extends StatelessWidget {
  const AppIconLabel({
    super.key,
    required this.label,
    required this.style,
    required this.color,
    this.icon,
    this.iconColor,
    this.iconSize,
    this.gap,
    this.isIconAfterLabel = false,
  });

  final String label;
  final TextStyle style;
  final Color color;
  final IconData? icon;
  final Color? iconColor;
  final double? iconSize;
  final Widget? gap;
  final bool isIconAfterLabel;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null && !isIconAfterLabel) ...[
          Icon(icon,
              size: iconSize ?? AppSizes.iconInCircle,
              color: iconColor ?? color),
          gap ?? Gap.w8,
        ],
        Flexible(
          child: Text(
            label,
            style: style.copyWith(color: color),
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.fade,
          ),
        ),
        if (icon != null && isIconAfterLabel) ...[
          gap ?? Gap.w8,
          Icon(icon,
              size: iconSize ?? AppSizes.iconInCircle,
              color: iconColor ?? color),
        ],
      ],
    );
  }
}
