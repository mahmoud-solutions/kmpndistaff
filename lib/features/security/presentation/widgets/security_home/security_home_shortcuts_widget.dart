import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_shortcut_chip_data.dart';
import '../../../../../core/widgets/app_shortcut_chip_row.dart';

class SecurityHomeShortcutsWidget extends StatelessWidget {
  const SecurityHomeShortcutsWidget({super.key, this.onShortcutPressed});

  final ValueChanged<int>? onShortcutPressed;

  @override
  Widget build(BuildContext context) {
    final shortcuts = [
      (AppIcons.cctv, LocaleKeys.securityHomeCameras.tr()),
      (AppIcons.doorOpen, LocaleKeys.securityHomeGates.tr()),
      (AppIcons.repeat, LocaleKeys.securityHomeHandovers.tr()),
      (AppIcons.chartColumn, LocaleKeys.securityHomeReport.tr()),
    ];
    return AppShortcutChipRow(
      chips: [
        for (var i = 0; i < shortcuts.length; i++)
          AppShortcutChipData(
            icon: shortcuts[i].$1,
            label: shortcuts[i].$2,
            onTap:
                onShortcutPressed == null ? () {} : () => onShortcutPressed!(i),
          ),
      ],
    );
  }
}
