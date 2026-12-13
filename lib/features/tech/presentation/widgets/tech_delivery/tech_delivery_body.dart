import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_info_line_data.dart';
import '../../../../../core/widgets/app_info_list.dart';
import '../../../../../core/widgets/app_status_chip.dart';
import '../tech_shared/tech_resident_row_widget.dart';

class TechDeliveryBody extends StatelessWidget {
  const TechDeliveryBody({
    super.key,
    required this.title,
    required this.line,
    required this.facts,
    required this.residentLetter,
    required this.residentName,
    this.onCallPressed,
  });

  final String title;
  final String line;
  final List<AppInfoLineData> facts;
  final String residentLetter;
  final String residentName;
  final VoidCallback? onCallPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppStatusChip(
                    icon: AppIcons.package,
                    label: LocaleKeys.techDeliveryWaitingPickup.tr()),
                Gap.h12,
                Text(title, style: AppTextStyles.title.tint(palette.text)),
                Gap.h8,
                Text(line,
                    style: AppTextStyles.body.tint(palette.textSecondary)),
                Gap.h16,
                AppInfoList(lines: facts),
              ],
            ),
          ),
          Gap.h12,
          TechResidentRowWidget(
            letter: residentLetter,
            name: residentName,
            onCallPressed: onCallPressed,
          ),
        ],
      ),
    );
  }
}
