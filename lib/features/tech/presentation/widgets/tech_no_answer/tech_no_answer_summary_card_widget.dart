import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_status_chip.dart';

class TechNoAnswerSummaryCardWidget extends StatelessWidget {
  const TechNoAnswerSummaryCardWidget(
      {super.key, required this.title, required this.line});

  final String title;
  final String line;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppStatusChip(
              icon: AppIcons.phoneMissed,
              label: LocaleKeys.techNoAnswerMissedCalls.tr()),
          Gap.h12,
          Text(title, style: AppTextStyles.section.tint(palette.text)),
          Gap.h4,
          Text(line,
              style: AppTextStyles.secondary.tint(palette.textSecondary)),
        ],
      ),
    );
  }
}
