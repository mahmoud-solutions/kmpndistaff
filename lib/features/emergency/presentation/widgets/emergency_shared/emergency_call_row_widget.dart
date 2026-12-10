import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_small_pill_button.dart';

class EmergencyCallRowWidget extends StatelessWidget {
  const EmergencyCallRowWidget({
    super.key,
    required this.icon,
    required this.title,
    required this.line,
    this.onCallPressed,
  });

  final IconData icon;
  final String title;
  final String line;
  final VoidCallback? onCallPressed;

  @override
  Widget build(BuildContext context) {
    return AppListRowCard(
      icon: icon,
      title: title,
      subtitle: line,
      trailing: AppSmallPillButton(
        label: LocaleKeys.commonCall.tr(),
        icon: AppIcons.phone,
        onPressed: onCallPressed ?? () {},
      ),
    );
  }
}
