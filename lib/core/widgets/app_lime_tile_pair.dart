import 'package:flutter/widgets.dart';

import '../theme/app_dimensions.dart';

class AppLimeTilePair extends StatelessWidget {
  const AppLimeTilePair(
      {super.key, required this.startTile, required this.endTile});

  final Widget startTile;
  final Widget endTile;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: startTile),
        Gap.w12,
        Expanded(child: endTile),
      ],
    );
  }
}
