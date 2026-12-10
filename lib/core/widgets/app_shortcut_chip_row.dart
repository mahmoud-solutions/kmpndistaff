import 'package:flutter/widgets.dart';

import '../theme/app_dimensions.dart';
import 'app_shortcut_chip.dart';
import 'app_shortcut_chip_data.dart';

class AppShortcutChipRow extends StatelessWidget {
  const AppShortcutChipRow({super.key, required this.chips});

  final List<AppShortcutChipData> chips;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSizes.chip,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: AppSpace.screenSide),
        itemCount: chips.length,
        separatorBuilder: (context, index) => Gap.w8,
        itemBuilder: (context, index) => AppShortcutChip(
            icon: chips[index].icon,
            label: chips[index].label,
            onTap: chips[index].onTap),
      ),
    );
  }
}
