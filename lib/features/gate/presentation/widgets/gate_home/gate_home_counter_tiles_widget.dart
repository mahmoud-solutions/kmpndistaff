import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/widgets/app_lime_tile.dart';
import '../../../../../core/widgets/app_lime_tile_pair.dart';

class GateHomeCounterTilesWidget extends StatelessWidget {
  const GateHomeCounterTilesWidget({
    super.key,
    required this.insideCount,
    required this.expectedCount,
    this.onInsidePressed,
    this.onExpectedPressed,
  });

  final int insideCount;
  final int expectedCount;
  final VoidCallback? onInsidePressed;
  final VoidCallback? onExpectedPressed;

  @override
  Widget build(BuildContext context) {
    return AppLimeTilePair(
      startTile: AppLimeTile(
          number: '$insideCount',
          label: LocaleKeys.gateHomeInsideNow.tr(),
          onTap: onInsidePressed),
      endTile: AppLimeTile(
        number: '$expectedCount',
        label: LocaleKeys.gateHomeExpectedHour.tr(),
        onTap: onExpectedPressed,
      ),
    );
  }
}
