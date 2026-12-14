import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_choice_data.dart';
import '../../../../../core/widgets/app_choice_list.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import 'tech_no_answer_summary_card_widget.dart';

class TechNoAnswerBody extends StatelessWidget {
  const TechNoAnswerBody(
      {super.key,
      required this.title,
      required this.line,
      required this.reasons,
      this.onPhotoPressed,
      this.onReasonChanged,
      this.photoAttached = false});

  final String title;
  final String line;
  final List<AppChoiceData> reasons;
  final VoidCallback? onPhotoPressed;
  final ValueChanged<int>? onReasonChanged;
  final bool photoAttached;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TechNoAnswerSummaryCardWidget(title: title, line: line),
          Gap.h24,
          Text(LocaleKeys.techNoAnswerWhatHappened.tr(),
              style: AppTextStyles.label.tint(context.palette.textSecondary)),
          Gap.h8,
          AppChoiceList(choices: reasons, onChanged: onReasonChanged),
          Gap.h12,
          AppListRowCard(
            icon: photoAttached ? AppIcons.circleCheck : AppIcons.camera,
            title: LocaleKeys.techNoAnswerDoorPhoto.tr(),
            subtitle: photoAttached
                ? LocaleKeys.techBackendPhotoAttached.tr()
                : LocaleKeys.techNoAnswerOptional.tr(),
            onTap: onPhotoPressed,
          ),
        ],
      ),
    );
  }
}
