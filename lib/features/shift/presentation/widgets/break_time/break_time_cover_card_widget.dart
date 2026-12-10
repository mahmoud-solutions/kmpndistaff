import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_letter_avatar.dart';

class BreakTimeCoverCardWidget extends StatelessWidget {
  const BreakTimeCoverCardWidget(
      {super.key, required this.coverLetter, required this.coverName});

  final String coverLetter;
  final String coverName;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppCard(
      child: Row(
        children: [
          AppLetterAvatar(letter: coverLetter),
          Gap.w12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  LocaleKeys.breakTimeCoverTitle
                      .tr(namedArgs: {'name': coverName}),
                  style: AppTextStyles.rowTitle.tint(palette.text),
                ),
                Text(LocaleKeys.breakTimeCoverLine.tr(),
                    style: AppTextStyles.secondary.tint(palette.textSecondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
