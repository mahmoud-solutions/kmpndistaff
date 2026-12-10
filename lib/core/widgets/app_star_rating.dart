import 'package:flutter/widgets.dart';

import '../extensions/context_extensions.dart';
import '../theme/app_dimensions.dart';
import 'app_star_painter.dart';

class AppStarRating extends StatelessWidget {
  const AppStarRating(
      {super.key, required this.filledCount, this.totalCount = 5, this.size});

  final int filledCount;
  final int totalCount;
  final double? size;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final starSize = size ?? AppSizes.iconLarge;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < totalCount; i++) ...[
          if (i > 0) Gap.w4,
          SizedBox.square(
            dimension: starSize,
            child: CustomPaint(
              painter: AppStarPainter(
                color: palette.text,
                isFilled: i < filledCount,
                strokeWidth: 2,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
