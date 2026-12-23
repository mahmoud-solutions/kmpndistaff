import 'package:flutter/widgets.dart';

import '../../../../../../core/extensions/context_extensions.dart';
import '../../../../../../core/theme/app_dimensions.dart';

class AnnouncementsReadRateBarWidget extends StatelessWidget {
  const AnnouncementsReadRateBarWidget({super.key, required this.share});

  final double share;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return ClipRRect(
      borderRadius: AppRadii.pillAll,
      child: SizedBox(
        height: AppSpace.s8,
        child: Stack(
          children: [
            Positioned.fill(child: ColoredBox(color: palette.circle)),
            FractionallySizedBox(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: share,
              child: ColoredBox(color: palette.selected),
            ),
          ],
        ),
      ),
    );
  }
}
