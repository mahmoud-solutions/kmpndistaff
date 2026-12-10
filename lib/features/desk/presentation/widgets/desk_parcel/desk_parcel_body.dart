import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_info_line_data.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_small_pill_button.dart';
import 'desk_parcel_card_widget.dart';

class DeskParcelBody extends StatelessWidget {
  const DeskParcelBody({
    super.key,
    required this.waitingSince,
    required this.title,
    required this.facts,
    required this.residentLetter,
    required this.residentName,
    required this.residentLine,
    this.onCallPressed,
  });

  final String waitingSince;
  final String title;
  final List<AppInfoLineData> facts;
  final String residentLetter;
  final String residentName;
  final String residentLine;
  final VoidCallback? onCallPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DeskParcelCardWidget(
              waitingSince: waitingSince, title: title, facts: facts),
          Gap.h12,
          AppListRowCard(
            letter: residentLetter,
            title: residentName,
            subtitle: residentLine,
            trailing: AppSmallPillButton(
              label: LocaleKeys.commonCall.tr(),
              icon: AppIcons.phone,
              onPressed: onCallPressed ?? () {},
            ),
          ),
        ],
      ),
    );
  }
}
