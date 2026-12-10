import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../localization/locale_keys.dart';
import '../theme/app_icons.dart';
import 'app_round_icon_button.dart';

class AppFlashlightButton extends StatefulWidget {
  const AppFlashlightButton({super.key, this.onChanged});

  final ValueChanged<bool>? onChanged;

  @override
  State<AppFlashlightButton> createState() => _AppFlashlightButtonState();
}

class _AppFlashlightButtonState extends State<AppFlashlightButton> {
  bool _isOn = false;

  void _toggle() {
    setState(() => _isOn = !_isOn);
    widget.onChanged?.call(_isOn);
  }

  @override
  Widget build(BuildContext context) {
    return AppRoundIconButton(
      icon: _isOn ? AppIcons.zapOff : AppIcons.zap,
      semanticLabel: LocaleKeys.commonFlashlight.tr(),
      onPressed: _toggle,
    );
  }
}
