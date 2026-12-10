import 'package:flutter/widgets.dart';

import '../extensions/context_extensions.dart';
import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../theme/app_text_styles.dart';
import 'app_route_point_state.dart';

class AppRoutePointMarker extends StatelessWidget {
  const AppRoutePointMarker(
      {super.key,
      required this.state,
      required this.size,
      this.number,
      this.isOnCard = true});

  final AppRoutePointState state;
  final double size;
  final int? number;
  final bool isOnCard;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final background = switch (state) {
      AppRoutePointState.done => AppColors.ink,
      AppRoutePointState.next => AppColors.lime,
      AppRoutePointState.remaining =>
        isOnCard ? palette.circle : AppColors.white,
    };
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        shape: BoxShape.circle,
        border: state == AppRoutePointState.remaining && !isOnCard
            ? Border.all(color: AppColors.ink, width: 2)
            : null,
      ),
      child: state == AppRoutePointState.done
          ? Icon(AppIcons.check, size: size * 0.5, color: AppColors.lime)
          : number == null
              ? null
              : Text(
                  '$number',
                  style: AppTextStyles.rowTitle
                      .copyWith(
                          fontWeight: FontWeight.w700, fontSize: size * 0.4)
                      .tint(
                        state == AppRoutePointState.remaining && isOnCard
                            ? palette.text
                            : AppColors.ink,
                      ),
                ),
    );
  }
}
