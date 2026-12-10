import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_small_pill_button.dart';

class TechResidentRowWidget extends StatelessWidget {
  const TechResidentRowWidget(
      {super.key,
      required this.letter,
      required this.name,
      this.onCallPressed});

  final String letter;
  final String name;
  final VoidCallback? onCallPressed;

  @override
  Widget build(BuildContext context) {
    return AppListRowCard(
      letter: letter,
      title: name,
      subtitle: LocaleKeys.techTaskResidentOwner.tr(),
      trailing: AppSmallPillButton(
        label: LocaleKeys.commonCall.tr(),
        icon: AppIcons.phone,
        onPressed: onCallPressed ?? () {},
      ),
    );
  }
}
